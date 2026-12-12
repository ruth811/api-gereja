<?php

namespace App\Controllers\Api;

use CodeIgniter\RESTful\ResourceController;
use App\Models\GerejaModel;
use CodeIgniter\Database\Exceptions\DatabaseException;
use CodeIgniter\HTTP\Exceptions\HTTPException;

class GerejaController extends ResourceController
{
    protected $modelName = 'App\Models\GerejaModel';
    protected $format    = 'json';

    // Helper untuk membaca input JSON
    private function getInput(): ?array
    {
        try {
            $input = $this->request->getJSON(true);
        } catch (HTTPException $e) {
            return null;
        }
        return is_array($input) && ! empty($input) ? $input : null;
    }

    // ID di URL harus angka bulat positif dan muat di tipe INT PostgreSQL
    private function isValidId($id): bool
    {
        return $id !== null
            && ctype_digit((string) $id)
            && (int) $id > 0
            && (int) $id <= 2147483647;
    }

    // Pelanggaran foreign key (id_wilayah / id_pendeta tidak ada) dijadikan 400, bukan 500
    private function failDatabase(DatabaseException $e)
    {
        if (stripos($e->getMessage(), 'foreign key') !== false) {
            return $this->fail('id_wilayah atau id_pendeta tidak terdaftar.', 400);
        }
        throw $e;
    }

    // 1 & 2. GET /api/gereja (dan GET dengan pencarian ?q= dan filter ?kabupaten=)
    public function index()
    {
        $data = $this->model->getGerejaLengkap(
            $this->request->getGet('q'),
            $this->request->getGet('kabupaten')
        );

        return $this->respond([
            'status'  => 200,
            'message' => 'Daftar gereja',
            'total'   => count($data),
            'data'    => $data
        ]);
    }

        // GET /api/gereja/baduta?kabupaten=Tebing Tinggi
    // MENGAMBIL data dari API Elvita (Express), lalu diringkas (hanya angka, tanpa NIK/nama)
    public function baduta()
    {
        $kabupaten = $this->request->getGet('kabupaten');
        if (! $kabupaten) {
            return $this->fail('Parameter kabupaten wajib diisi.', 400);
        }

        // Alamat API Elvita: ganti IP-ELVITA dengan IP laptopnya
        $url = rtrim((string) env('POSYANDU_API_URL', ''), '/') . '/balita';

        try {
            $client   = service('curlrequest', ['timeout' => 5, 'http_errors' => false]);
            $response = $client->get($url);
        } catch (\Throwable $e) {
            return $this->fail('API baduta tidak bisa dihubungi.', 502);
        }

        if ($response->getStatusCode() !== 200) {
            return $this->fail('API baduta membalas status ' . $response->getStatusCode(), 502);
        }

        $json = json_decode($response->getBody(), true);
        if (! is_array($json)) {
            return $this->fail('Balasan API baduta bukan JSON yang valid.', 502);
        }

        $semua = $json['data'] ?? [];

        // Filter per kabupaten jika data Elvita memiliki kolom wilayah;
        // jika tidak ada kolom wilayah, data Elvita saat ini khusus Tebing Tinggi.
        $target = strtolower(trim(preg_replace('/^(kota|kabupaten|kab\.?)\s+/i', '', $kabupaten)));
        $adaKolomWilayah = ! empty($semua) && (
            isset($semua[0]['kabupaten']) || isset($semua[0]['kota']) || isset($semua[0]['alamat'])
        );

        if ($adaKolomWilayah) {
            $semua = array_values(array_filter($semua, static function ($b) use ($target) {
                $val = strtolower((string) ($b['kabupaten'] ?? $b['kota'] ?? $b['alamat'] ?? ''));
                return $target !== '' && str_contains($val, $target);
            }));
        } elseif ($target !== 'tebing tinggi') {
            $semua = [];
        }

        // Hanya angka ringkasan, tanpa NIK, nama, atau nomor HP
        $ringkasan = [
            'total_baduta' => count($semua),
            'total_ibu'    => count(array_unique(array_column($semua, 'ibu_id'))),
            'laki_laki'    => count(array_filter($semua, fn ($b) => ($b['jenis_kelamin'] ?? '') === 'L')),
            'perempuan'    => count(array_filter($semua, fn ($b) => ($b['jenis_kelamin'] ?? '') === 'P')),
        ];

        return $this->respond([
            'status'    => 200,
            'message'   => 'Ringkasan baduta (dari API Elvita) dan gereja di wilayah terkait',
            'kabupaten' => $kabupaten,
            'baduta'    => $ringkasan,
            'gereja'    => $this->model->getGerejaLengkap(null, $kabupaten),
        ]);
    }
    // POST /api/gereja/kirim-baduta?kabupaten=Tebing Tinggi
    // MENGIRIM daftar gereja ke API posyandu milik Elvita, satu per satu,
    // lewat POST /gereja-mitra. Datanya disimpan di database Elvita.
    public function kirimKeBaduta()
    {
        $kabupaten = $this->request->getGet('kabupaten');
        if (! $kabupaten) {
            return $this->fail('Parameter kabupaten wajib diisi.', 400);
        }

        // Alamat API Elvita dibaca dari .env supaya mudah diganti tanpa mengubah kode
        $base = rtrim((string) env('POSYANDU_API_URL', ''), '/');
        if ($base === '') {
            return $this->fail('POSYANDU_API_URL belum diisi di file .env.', 500);
        }
        $url = $base . '/gereja-mitra';

        // Ambil gereja dari database sendiri (sudah difilter per kabupaten)
        $gereja = $this->model->getGerejaLengkap(null, $kabupaten);
        if (empty($gereja)) {
            return $this->failNotFound("Tidak ada gereja untuk kabupaten {$kabupaten}.");
        }

        $client   = service('curlrequest', ['timeout' => 5, 'http_errors' => false]);
        $terkirim = 0;   // berhasil disimpan Elvita (201)
        $sudahAda = 0;   // sudah ada di sisi Elvita (409), dilewati
        $gagal    = [];  // gagal karena alasan lain

        foreach ($gereja as $g) {
            // Hanya kolom yang dibutuhkan API Elvita yang dikirim
            $payload = [
                'id_gereja'    => $g['id_gereja'],
                'nama_gereja'  => $g['nama_gereja'],
                'alamat'       => $g['alamat'],
                'kabupaten'    => $g['kabupaten'],
                'nama_pendeta' => $g['nama_pendeta'],
                'no_telepon'   => $g['no_telepon'],
            ];

            try {
                $res  = $client->post($url, ['json' => $payload]);
                $code = $res->getStatusCode();
            } catch (\Throwable $e) {
                // API Elvita mati atau tidak terjangkau: catat dan lanjut ke gereja berikutnya
                $gagal[] = ['id_gereja' => $g['id_gereja'], 'alasan' => 'API Elvita tidak bisa dihubungi'];
                continue;
            }

            if ($code === 201 || $code === 200) {
                $terkirim++;
            } elseif ($code === 409) {
                $sudahAda++;   // duplikat: bukan error, lanjut saja
            } else {
                $gagal[] = ['id_gereja' => $g['id_gereja'], 'alasan' => "API Elvita membalas status {$code}"];
            }
        }

        return $this->respond([
            'status'     => 200,
            'message'    => 'Pengiriman data gereja ke API posyandu selesai',
            'total'      => count($gereja),
            'terkirim'   => $terkirim,
            'sudah_ada'  => $sudahAda,
            'gagal'      => $gagal,
        ]);
    }

    // 3 & 10. GET /api/gereja/{id}
    public function show($id = null)
    {
        $data = $this->isValidId($id) ? $this->model->find($id) : null;
        if (!$data) {
            return $this->failNotFound("Gereja dengan id ($id) tidak ditemukan.");
        }

        return $this->respond([
            'status'  => 200,
            'message' => 'Detail gereja',
            'data'    => $data
        ]);
    }

    // 4, 5, & 11. POST /api/gereja
    public function create()
    {
        $input = $this->getInput();
        if ($input === null) {
            return $this->fail('Body request harus berupa JSON dan tidak boleh kosong.', 400);
        }

        // Cek ID duplikat (hanya jika ID berupa angka valid; selain itu biar ditangkap validasi model)
        if (isset($input['id_gereja']) && $this->isValidId($input['id_gereja'])
            && $this->model->find($input['id_gereja'])) {
            return $this->failValidationErrors([
                'id_gereja' => 'ID Gereja sudah terdaftar di database.'
            ]);
        }

        try {
            $ok = $this->model->insert($input);
        } catch (DatabaseException $e) {
            return $this->failDatabase($e);
        }

        if (!$ok) {
            return $this->failValidationErrors($this->model->errors());
        }

        return $this->respondCreated([
            'status'  => 201,
            'message' => 'Gereja berhasil ditambahkan.',
            'data'    => $this->model->find($input['id_gereja'])
        ]);
    }

    // 6, 7, & 8. PUT/PATCH /api/gereja/{id}
    public function update($id = null)
    {
        if (! $this->isValidId($id) || ! $this->model->find($id)) {
            return $this->failNotFound("Data gereja dengan ID {$id} tidak ditemukan.");
        }

        $input = $this->getInput();

        if ($input === null) {
            return $this->fail('Body request harus berupa JSON dan tidak boleh kosong.', 400);
        }

        // Pengecekan ID body dengan ID URL
        if (isset($input['id_gereja']) && (string) $input['id_gereja'] !== (string) $id) {
            return $this->failValidationErrors([
                'id_gereja' => 'ID gereja pada body request tidak cocok dengan Data ID.'
            ]);
        }

        // Primary key tidak diubah lewat update
        unset($input['id_gereja']);
        if (empty($input)) {
            return $this->fail('Tidak ada field yang diubah.', 400);
        }

        // Aturan validasi khusus update (tanpa is_unique: nama gereja boleh sama, mis. "RESORT LAU MIL" ada 2 di data)
        $validationRules = [
            'id_wilayah'  => 'permit_empty|integer|greater_than[0]|less_than[2147483648]',
            'id_pendeta'  => 'permit_empty|integer|greater_than[0]|less_than[2147483648]',
            'nama_gereja' => 'required|min_length[3]|max_length[200]',
            'kategori'    => 'permit_empty|in_list[Resort,Jemaat Khusus]',
            'alamat'      => 'permit_empty|string',
            'latitude'    => 'permit_empty|numeric|greater_than_equal_to[-90]|less_than_equal_to[90]',
            'longitude'   => 'permit_empty|numeric|greater_than_equal_to[-180]|less_than_equal_to[180]',
            'kabupaten'   => 'permit_empty|max_length[100]',
        ];

        $this->model->setValidationRules($validationRules);

        try {
            $ok = $this->model->update($id, $input);
        } catch (DatabaseException $e) {
            return $this->failDatabase($e);
        }

        if (! $ok) {
            return $this->failValidationErrors($this->model->errors());
        }

        return $this->respond([
            'status'  => 200,
            'message' => 'Data gereja berhasil diperbarui.',
            'data'    => $this->model->find($id),
        ]);
    }

    // 9. DELETE /api/gereja/{id}
    public function delete($id = null)
    {
        if (! $this->isValidId($id) || !$this->model->find($id)) {
            return $this->failNotFound("Gereja dengan id ($id) tidak ditemukan.");
        }

        $this->model->delete($id);
        return $this->respondDeleted([
            'status'  => 200,
            'message' => "Gereja dengan id ($id) berhasil dihapus."
        ]);
    }
}