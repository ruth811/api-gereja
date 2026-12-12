<?php

namespace App\Models;

use CodeIgniter\Model;

class PendetaModel extends Model
{
    protected $table            = 'gereja.pendeta';
    protected $primaryKey       = 'id_pendeta';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $allowedFields    = ['nama_pendeta', 'no_telepon'];
}