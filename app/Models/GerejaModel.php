<?php

namespace App\Models;

use CodeIgniter\Model;

class GerejaModel extends Model
{
    protected $table            = 'gereja.unit_gereja';
    protected $primaryKey       = 'id_gereja';
    protected $returnType       = 'array';
    protected $useAutoIncrement = false; // id_gereja INT PRIMARY KEY (bukan SERIAL), diisi manual
    protected $allowedFields    = [
        'id_gereja',
        'id_wilayah',
        'id_pendeta',
        'nama_gereja',
        'kategori',
        'alamat',
        'latitude',
        'longitude',
        'kabupaten'
    ];

    protected $useTimestamps = false;

    // Rules validasi agar mengembalikan HTTP 400 saat input salah.
    // Cek ID duplikat dilakukan di Controller (bukan is_unique) karena tabel berada di schema "gereja".
    protected $validationRules = [
        'id_gereja'   => 'required|integer|greater_than[0]|less_than[2147483648]',
        'id_wilayah'  => 'required|integer|greater_than[0]|less_than[2147483648]',
        'id_pendeta'  => 'permit_empty|integer|greater_than[0]|less_than[2147483648]',
        'nama_gereja' => 'required|min_length[3]|max_length[200]',
        'kategori'    => 'required|in_list[Resort,Jemaat Khusus]',
        'alamat'      => 'permit_empty|string',
        'latitude'    => 'permit_empty|numeric|greater_than_equal_to[-90]|less_than_equal_to[90]',
        'longitude'   => 'permit_empty|numeric|greater_than_equal_to[-180]|less_than_equal_to[180]',
        'kabupaten'   => 'permit_empty|max_length[100]',
    ];

    protected $validationMessages = [
        'id_gereja' => [
            'required' => 'ID Gereja wajib diisi.',
            'integer'  => 'ID Gereja harus berupa angka.',
        ],
        'id_wilayah' => [
            'required' => 'ID Wilayah wajib diisi.',
            'integer'  => 'ID Wilayah harus berupa angka.',
        ],
        'id_pendeta' => [
            'integer' => 'ID Pendeta harus berupa angka.',
        ],
        'nama_gereja' => [
            'required'   => 'Nama gereja wajib diisi.',
            'min_length' => 'Nama gereja minimal 3 karakter.',
        ],
        'kategori' => [
            'required' => 'Kategori wajib diisi.',
            'in_list'  => 'Kategori harus salah satu dari: Resort atau Jemaat Khusus.',
        ],
        'latitude'  => ['numeric' => 'Latitude harus berupa angka (-90 sampai 90).'],
        'longitude' => ['numeric' => 'Longitude harus berupa angka (-180 sampai 180).'],
    ];

    // Method untuk mengambil data gabungan (JOIN), opsional pencarian $q dan filter $kabupaten
    public function getGerejaLengkap(?string $q = null, ?string $kabupaten = null)
    {
        $this->select('gereja.unit_gereja.*, wilayah.wilayah_operasional.nama_wilayah, wilayah.wilayah_operasional.cakupan_area, gereja.pendeta.nama_pendeta, gereja.pendeta.no_telepon')
             ->join('wilayah.wilayah_operasional', 'wilayah.wilayah_operasional.id_wilayah = gereja.unit_gereja.id_wilayah', 'left')
             ->join('gereja.pendeta', 'gereja.pendeta.id_pendeta = gereja.unit_gereja.id_pendeta', 'left');

        if ($q) {
            $this->groupStart()
                 ->like('gereja.unit_gereja.nama_gereja', $q, 'both', null, true) // ILIKE
                 ->orLike('gereja.unit_gereja.alamat', $q, 'both', null, true)
                 ->orLike('gereja.pendeta.nama_pendeta', $q, 'both', null, true)
                 ->groupEnd();
        }

        // Filter kabupaten/kota. Awalan "Kota"/"Kabupaten" dibuang dan spasi diabaikan,
        // supaya "Kota Medan" cocok dengan "Medan" dan "Batu Bara" cocok dengan "Batubara".
        // Pakai kolom kabupaten kalau sudah terisi; kalau masih kosong,
        // kembali ke teks cakupan_area wilayah.
        if ($kabupaten) {
            $k = preg_replace('/^(kota|kabupaten|kab\.?)\s+/i', '', trim($kabupaten));
            $k = str_replace(' ', '', $k);
            if ($k !== '') {
                $like = $this->db->escape('%' . $k . '%');
                $this->where(
                    "(REPLACE(COALESCE(gereja.unit_gereja.kabupaten, ''), ' ', '') ILIKE {$like}
                      OR (gereja.unit_gereja.kabupaten IS NULL
                          AND REPLACE(wilayah.wilayah_operasional.cakupan_area, ' ', '') ILIKE {$like}))",
                    null,
                    false
                );
            }
        }

        return $this->orderBy('gereja.unit_gereja.id_gereja', 'ASC')->findAll();
    }
}