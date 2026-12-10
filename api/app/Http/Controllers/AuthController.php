<?php

namespace App\Http\Controllers;

use App\Models\AppSetting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    private const KEY = 'manager_password_hash';
    private const DEFAULT_PASSWORD = 'salingka123';

    private function currentHash(): string
    {
        $stored = AppSetting::where('kunci', self::KEY)->value('nilai');

        return $stored ?: Hash::make(self::DEFAULT_PASSWORD);
    }

    public function status()
    {
        $hasCustom = AppSetting::where('kunci', self::KEY)->exists();

        return response()->json([
            'has_custom_password' => $hasCustom,
            'default_hint' => $hasCustom ? null : 'Password awal: salingka123 (segera ubah di Pengaturan)',
        ]);
    }

    public function login(Request $request)
    {
        $data = $request->validate([
            'password' => 'required|string',
        ]);

        if (! Hash::check($data['password'], $this->currentHash())) {
            return response()->json(['message' => 'Password salah.'], 401);
        }

        return response()->json(['ok' => true]);
    }

    public function updatePassword(Request $request)
    {
        $data = $request->validate([
            'current_password' => 'required|string',
            'new_password' => 'required|string|min:4|max:64|confirmed',
        ]);

        if (! Hash::check($data['current_password'], $this->currentHash())) {
            return response()->json(['message' => 'Password lama tidak sesuai.'], 422);
        }

        AppSetting::updateOrCreate(
            ['kunci' => self::KEY],
            ['nilai' => Hash::make($data['new_password'])]
        );

        return response()->json(['message' => 'Password aplikasi berhasil diperbarui.']);
    }
}
