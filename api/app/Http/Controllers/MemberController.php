<?php

namespace App\Http\Controllers;

use App\Models\Member;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class MemberController extends Controller
{
    public function index()
    {
        return Member::with('roles')->orderBy('nama')->get();
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'nama' => 'required|string|max:255',
            'no_hp' => 'nullable|string|max:20',
            'status_aktif' => 'boolean',
            'role_ids' => 'array',
            'role_ids.*' => 'exists:roles,id',
            'kampus' => 'nullable|string|max:100',
            'tahun_masuk' => 'nullable|integer|min:2000|max:2100',
            'status_keterangan' => 'nullable|string|max:100',
            'bank' => 'nullable|string|max:255',
            'no_rekening' => 'nullable|string|max:255',
            'atas_nama' => 'nullable|string|max:255',
        ]);

        $member = Member::create(collect($data)->except('role_ids')->toArray());
        $member->roles()->sync($data['role_ids'] ?? []);

        return response()->json($member->load('roles'), 201);
    }

    public function show(Member $member)
    {
        return $member->load('roles');
    }

    public function update(Request $request, Member $member)
    {
        $data = $request->validate([
            'nama' => 'sometimes|required|string|max:255',
            'no_hp' => 'nullable|string|max:20',
            'status_aktif' => 'boolean',
            'role_ids' => 'array',
            'role_ids.*' => 'exists:roles,id',
'kampus' => 'nullable|string|max:100',
'tahun_masuk' => 'nullable|integer|min:2000|max:2100',
'status_keterangan' => 'nullable|string|max:100',
            'bank' => 'nullable|string|max:255',
            'no_rekening' => 'nullable|string|max:255',
            'atas_nama' => 'nullable|string|max:255',
        ]);

        $member->update(collect($data)->except('role_ids')->toArray());
        if ($request->has('role_ids')) {
            $member->roles()->sync($data['role_ids']);
        }

        return $member->load('roles');
    }

    public function destroy(Member $member)
    {
        DB::transaction(function () use ($member) {
            $member->roles()->detach();
            DB::table('booking_assignments')->where('member_id', $member->id)->delete();
            DB::table('honor_payments')->where('member_id', $member->id)->delete();
            DB::table('attendances')->where('member_id', $member->id)->delete();
            $member->delete();
        });

        return response()->json(null, 204);
    }
}