<?php

namespace Tests\Feature;

use App\Models\Booking;
use App\Models\BookingAssignment;
use App\Models\BookingDance;
use App\Models\Client;
use App\Models\Dance;
use App\Models\HonorPayment;
use App\Models\Member;
use App\Models\Role;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class PembukuanTest extends TestCase
{
    use RefreshDatabase;

    public function test_monthly_pembukuan_flow_and_kas_split(): void
    {
        $client = Client::create([
            'nama' => 'Dr. Erman Sutan',
            'no_wa' => '081234567890',
            'sumber' => 'WhatsApp',
        ]);

        $booking = Booking::create([
            'client_id' => $client->id,
            'jenis_acara' => 'Resepsi Baralek',
            'tanggal' => '2026-12-10',
            'total_biaya' => 7000000,
            'status' => 'dp',
        ]);

        // 1. Tambah pemasukan event (DP)
        $resDp = $this->postJson('/api/pembukuan/transactions', [
            'booking_id' => $booking->id,
            'sumber' => 'event',
            'jenis' => 'pemasukan',
            'kategori' => 'DP Masuk',
            'keterangan' => 'DP 50% Resepsi Baralek',
            'catatan' => 'Dr. Erman Sutan • Transfer',
            'status_label' => 'DP Masuk',
            'jumlah' => 3500000,
            'tanggal' => '2026-12-08',
        ]);

        $resDp->assertCreated()
            ->assertJsonCount(1, 'rincian_masuk');
        $this->assertEquals('dp', $booking->fresh()->status);

        // 2. Tambah pengeluaran operasional tanpa booking_id
        $resOps = $this->postJson('/api/pembukuan/transactions', [
            'sumber' => 'operasional',
            'jenis' => 'pengeluaran',
            'kategori' => 'Logistik',
            'keterangan' => 'Sewa Pick-up Alat Musik',
            'catatan' => 'Gandang Tambua & Talempong',
            'status_label' => 'Kas Operasional',
            'jumlah' => 500000,
            'tanggal' => '2026-12-10',
        ]);

        $resOps->assertCreated()
            ->assertJsonPath('ringkasan.pemasukan', 3500000)
            ->assertJsonPath('ringkasan.pengeluaran', 500000)
            ->assertJsonPath('ringkasan.laba_bersih', 3000000)
            ->assertJsonCount(1, 'profit_per_event')
            ->assertJsonCount(1, 'rincian_keluar');

        // 3. Atur kas PER EVENT menjadi persentase 20%
        $this->putJson("/api/pembukuan/bookings/{$booking->id}/kas", [
            'kas_tipe' => 'persen',
            'kas_nilai' => 20,
            'bulan' => '2026-12',
        ])->assertOk()
            ->assertJsonPath('profit_per_event.0.kas_tipe', 'persen')
            ->assertJsonPath('profit_per_event.0.kas_sanggar', 700000)
            ->assertJsonPath('profit_per_event.0.dana_honor', 2800000)
            ->assertJsonPath('ringkasan.kas_sanggar', 700000)
            ->assertJsonPath('ringkasan.kas_bersih_bulan', 200000);

        // 4. Ubah kas PER EVENT menjadi nominal tetap Rp 1.000.000
        $this->putJson("/api/pembukuan/bookings/{$booking->id}/kas", [
            'kas_tipe' => 'nominal',
            'kas_nilai' => 1000000,
            'bulan' => '2026-12',
        ])->assertOk()
            ->assertJsonPath('profit_per_event.0.kas_tipe', 'nominal')
            ->assertJsonPath('profit_per_event.0.kas_sanggar', 1000000)
            ->assertJsonPath('profit_per_event.0.dana_honor', 2500000)
            ->assertJsonPath('ringkasan.kas_sanggar', 1000000)
            ->assertJsonPath('ringkasan.kas_bersih_bulan', 500000);

        // 5. Filter operasional hanya menampilkan 1 transaksi
        $this->getJson('/api/pembukuan?bulan=2026-12&filter=operasional')
            ->assertOk()
            ->assertJsonCount(1, 'transaksi');

        // 6. Endpoint absensi latihan tetap tersedia
        $this->getJson('/api/attendances?tanggal=2026-12-09')->assertOk();
    }

    public function test_booking_and_honor_integrate_into_pembukuan(): void
    {
        $client = Client::create(['nama' => 'Uni Sari', 'sumber' => 'WhatsApp']);
        $dance = Dance::create(['nama_tari' => 'Tari Piring', 'kategori' => 'Tradisional', 'harga_dasar' => 2000000]);
        $role = Role::create(['nama_peran' => 'Penari', 'kategori' => 'Penari']);
        $member = Member::create(['nama' => 'Rina', 'status_aktif' => true]);

        // Booking baru dengan status lunas otomatis mencatat pemasukan di pembukuan
        $resBooking = $this->postJson('/api/bookings', [
            'client_id' => $client->id,
            'jenis_acara' => 'Wisuda IMAMI',
            'tanggal' => '2026-12-15',
            'total_biaya' => 2000000,
            'status' => 'lunas',
            'dance_ids' => [$dance->id],
            'tanggal_bayar' => '2026-12-12',
        ])->assertCreated();

        $bookingId = $resBooking->json('id');

        // Cek pembukuan bulan 2026-12 langsung ada pemasukan dari Wisuda IMAMI
        $this->getJson('/api/pembukuan?bulan=2026-12')
            ->assertOk()
            ->assertJsonPath('ringkasan.pemasukan', 2000000)
            ->assertJsonPath('rincian_masuk.0.tanggal', '2026-12-12');

        // Honor dibayar otomatis tercatat sebagai pengeluaran Bagi Hasil di pembukuan
        $bd = BookingDance::where('booking_id', $bookingId)->first();
        BookingAssignment::create([
            'booking_dance_id' => $bd->id,
            'role_id' => $role->id,
            'member_id' => $member->id,
        ]);

        $this->postJson("/api/bookings/$bookingId/honor/hitung")
            ->assertOk()
            ->assertJsonPath('jumlah_pemain', 1)
            ->assertJsonPath('data.0.jumlah_honor', 0);

        $honor = HonorPayment::where('booking_id', $bookingId)->first();

        // Manajer mengatur kas event dan nominal honor secara manual
        $this->putJson("/api/bookings/$bookingId/honor/kas", [
            'kas_tipe' => 'nominal',
            'kas_nilai' => 500000,
        ])->assertOk()
            ->assertJsonPath('kas_sanggar', 500000)
            ->assertJsonPath('dana_honor', 1500000);

        $this->putJson("/api/bookings/$bookingId/honor/{$honor->id}", [
            'jumlah_honor' => 600000,
            'status_bayar' => 'sudah',
        ])->assertOk()
            ->assertJsonPath('sudah_dibayar_count', 1)
            ->assertJsonPath('selisih', 900000);

        $this->getJson('/api/pembukuan?bulan=' . now()->format('Y-m'))
            ->assertOk();

        $this->assertDatabaseHas('transactions', [
            'honor_payment_id' => $honor->id,
            'jenis' => 'pengeluaran',
            'kategori' => 'Bagi Hasil',
        ]);
    }

    public function test_manager_password_auth_and_update(): void
    {
        // Default password awal: salingka123
        $this->getJson('/api/auth/status')
            ->assertOk()
            ->assertJsonPath('has_custom_password', false);

        $this->postJson('/api/auth/login', ['password' => 'salah'])
            ->assertUnauthorized();

        $this->postJson('/api/auth/login', ['password' => 'salingka123'])
            ->assertOk()
            ->assertJsonPath('ok', true);

        $this->putJson('/api/auth/password', [
            'current_password' => 'salingka123',
            'new_password' => 'imami2026',
            'new_password_confirmation' => 'imami2026',
        ])->assertOk();

        $this->postJson('/api/auth/login', ['password' => 'salingka123'])
            ->assertUnauthorized();

        $this->postJson('/api/auth/login', ['password' => 'imami2026'])
            ->assertOk();
    }

    public function test_member_with_assignments_and_honor_can_be_deleted(): void
    {
        $client = Client::create(['nama' => 'Pak Budi', 'sumber' => 'WhatsApp']);
        $dance = Dance::create(['nama_tari' => 'Tari Indang', 'kategori' => 'Tradisional', 'harga_dasar' => 1500000]);
        $role = Role::create(['nama_peran' => 'Penari', 'kategori' => 'Penari']);
        $member = Member::create(['nama' => 'Siti', 'status_aktif' => true]);
        $member->roles()->attach($role->id);

        $booking = Booking::create([
            'client_id' => $client->id,
            'jenis_acara' => 'Acara Kampus',
            'tanggal' => '2026-12-20',
            'total_biaya' => 1500000,
            'status' => 'lunas',
        ]);
        $bd = BookingDance::create([
            'booking_id' => $booking->id,
            'dance_id' => $dance->id,
        ]);
        BookingAssignment::create([
            'booking_dance_id' => $bd->id,
            'role_id' => $role->id,
            'member_id' => $member->id,
        ]);

        $this->postJson("/api/bookings/{$booking->id}/honor/hitung")->assertOk();
        $honor = HonorPayment::where('member_id', $member->id)->first();
        $this->putJson("/api/bookings/{$booking->id}/honor/{$honor->id}", [
            'jumlah_honor' => 300000,
            'status_bayar' => 'sudah',
        ])->assertOk();

        // Hapus anggota meskipun sudah punya peran, penugasan, dan riwayat honor
        $this->deleteJson("/api/members/{$member->id}")
            ->assertNoContent();

        $this->assertDatabaseMissing('members', ['id' => $member->id]);
        $this->assertDatabaseMissing('booking_assignments', ['member_id' => $member->id]);
        $this->assertDatabaseMissing('honor_payments', ['member_id' => $member->id]);
        // Catatan transaksi di pembukuan tetap terjaga
        $this->assertDatabaseHas('transactions', [
            'booking_id' => $booking->id,
            'keterangan' => 'Honor Siti',
            'honor_payment_id' => null,
        ]);
    }
}
