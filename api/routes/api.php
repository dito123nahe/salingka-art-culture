<?php
use App\Http\Controllers\AttendanceController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\MemberController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\RoleController;
use App\Http\Controllers\DanceController;
use App\Http\Controllers\ClientController;
use App\Http\Controllers\BookingController;
use App\Http\Controllers\AssignmentController;
use App\Http\Controllers\TransactionController;
use App\Http\Controllers\HonorController;
use App\Http\Controllers\ScheduleController;
use App\Http\Controllers\DashboardController;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

Route::get('auth/status', [AuthController::class, 'status']);
Route::post('auth/login', [AuthController::class, 'login']);
Route::put('auth/password', [AuthController::class, 'updatePassword']);

Route::apiResource('members', MemberController::class);
Route::apiResource('roles', RoleController::class);
Route::apiResource('dances', DanceController::class);
Route::apiResource('clients', ClientController::class);
Route::apiResource('bookings', BookingController::class);
Route::get('bookings/{booking}/assignments', [AssignmentController::class, 'show']);
Route::put('bookings/{booking}/assignments', [AssignmentController::class, 'sync']);
Route::get('attendances', [AttendanceController::class, 'index']);
Route::post('attendances', [AttendanceController::class, 'store']);
Route::get('attendances/rekap', [AttendanceController::class, 'rekap']);
Route::get('pembukuan', [TransactionController::class, 'monthlyIndex']);
Route::post('pembukuan/transactions', [TransactionController::class, 'monthlyStore']);
Route::put('pembukuan/transactions/{transaction}', [TransactionController::class, 'monthlyUpdate']);
Route::delete('pembukuan/transactions/{transaction}', [TransactionController::class, 'monthlyDestroy']);
Route::put('pembukuan/bookings/{booking}/kas', [TransactionController::class, 'updateBookingKas']);
Route::get('bookings/{booking}/honor', [HonorController::class, 'index']);
Route::post('bookings/{booking}/honor/hitung', [HonorController::class, 'hitung']);
Route::put('bookings/{booking}/honor/kas', [HonorController::class, 'updateKas']);
Route::put('bookings/{booking}/honor/{honor}', [HonorController::class, 'update']);
Route::get('kalender', [ScheduleController::class, 'kalender']);
Route::put('kalender/latihan', [ScheduleController::class, 'updateLatihan']);
Route::get('templates', [ScheduleController::class, 'templates']);
Route::put('templates/{kode}', [ScheduleController::class, 'updateTemplate']);
Route::get('beranda', [DashboardController::class, 'index']);
