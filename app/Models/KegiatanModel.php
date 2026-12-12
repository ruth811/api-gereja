<?php

namespace App\Models;

use CodeIgniter\Model;

class KegiatanModel extends Model
{
    protected $table         = 'gereja.kegiatan_pendampingan';
    protected $primaryKey    = 'id_kegiatan';
    protected $returnType    = 'array';
    protected $allowedFields = ['id_gereja', 'jenis_kegiatan', 'jadwal', 'jumlah_sasaran', 'keterangan', 'dikirim_oleh'];

    protected $validationRules = [
        'id_gereja'      => 'required|integer|greater_than[0]|less_than[2147483648]',
        'jenis_kegiatan' => 'required|min_length[3]|max_length[100]',
        'jadwal'         => 'permit_empty|valid_date[Y-m-d]',
        'jumlah_sasaran' => 'permit_empty|integer|greater_than_equal_to[0]',
        'keterangan'     => 'permit_empty|string',
        'dikirim_oleh'   => 'permit_empty|max_length[100]',
    ];

    public function getLengkap(?int $idGereja = null)
    {
        $this->select('gereja.kegiatan_pendampingan.*, gereja.unit_gereja.nama_gereja')
             ->join('gereja.unit_gereja', 'gereja.unit_gereja.id_gereja = gereja.kegiatan_pendampingan.id_gereja', 'left');

        if ($idGereja) {
            $this->where('gereja.kegiatan_pendampingan.id_gereja', $idGereja);
        }

        return $this->orderBy('gereja.kegiatan_pendampingan.id_kegiatan', 'DESC')->findAll();
    }
}