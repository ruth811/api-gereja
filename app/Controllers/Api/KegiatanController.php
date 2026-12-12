<?php

namespace App\Controllers\Api;

use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\Database\Exceptions\DatabaseException;
use CodeIgniter\HTTP\Exceptions\HTTPException;

class KegiatanController extends ResourceController
{
    protected $modelName = 'App\Models\KegiatanModel';
    protected $format    = 'json';

    // GET /api/kegiatan  (opsional ?id_gereja=5)
    public function index()
    {
        $idGereja = $this->request->getGet('id_gereja');
        $data = $this->model->getLengkap(ctype_digit((string) $idGereja) ? (int) $idGereja : null);

        return $this->respond([
            'status'  => 200,
            'message' => 'Daftar kegiatan pendampingan',
            'total'   => count($data),
            'data'    => $data,
        ]);
    }

    // GET /api/kegiatan/{id}
    public function show($id = null)
    {
        $data = ctype_digit((string) $id) ? $this->model->find($id) : null;
        if (! $data) {
            return $this->failNotFound("Kegiatan dengan id ($id) tidak ditemukan.");
        }
        return $this->respond(['status' => 200, 'message' => 'Detail kegiatan', 'data' => $data]);
    }

    // POST /api/kegiatan  (endpoint "menerima data")
    public function create()
    {
        try {
            $input = $this->request->getJSON(true);
        } catch (HTTPException $e) {
            $input = null;
        }
        if (! is_array($input) || empty($input)) {
            return $this->fail('Body request harus berupa JSON dan tidak boleh kosong.', 400);
        }

        try {
            $id = $this->model->insert($input);
        } catch (DatabaseException $e) {
            if (stripos($e->getMessage(), 'foreign key') !== false) {
                return $this->fail('id_gereja tidak terdaftar.', 400);
            }
            throw $e;
        }

        if (! $id) {
            return $this->failValidationErrors($this->model->errors());
        }

        return $this->respondCreated([
            'status'  => 201,
            'message' => 'Kegiatan berhasil diterima dan disimpan.',
            'data'    => $this->model->find($id),
        ]);
    }

    // DELETE /api/kegiatan/{id}
    public function delete($id = null)
    {
        if (! ctype_digit((string) $id) || ! $this->model->find($id)) {
            return $this->failNotFound("Kegiatan dengan id ($id) tidak ditemukan.");
        }
        $this->model->delete($id);
        return $this->respondDeleted(['status' => 200, 'message' => "Kegiatan dengan id ($id) berhasil dihapus."]);
    }
}