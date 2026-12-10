<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Member extends Model
{
  protected $fillable = [
    'nama', 'no_hp', 'kampus', 'tahun_masuk',
    'status_aktif', 'status_keterangan',
];

    protected $casts = [
        'status_aktif' => 'boolean',
    ];

    public function roles()
    {
        return $this->belongsToMany(Role::class, 'member_roles');
    }
}