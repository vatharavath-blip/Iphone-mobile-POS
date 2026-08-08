<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\MenuController;
use App\Http\Controllers\Api\TableController;
use App\Http\Controllers\Api\OrderController;
use App\Http\Controllers\Api\ReportController;

Route::prefix('v1')->group(function () {
    // Menu Endpoints
    Route::get('/menu', [MenuController::class, 'index']);
    Route::post('/menu', [MenuController::class, 'store']);
    Route::put('/menu/{id}', [MenuController::class, 'update']);
    Route::delete('/menu/{id}', [MenuController::class, 'destroy']);

    // Table Endpoints
    Route::get('/tables', [TableController::class, 'index']);
    Route::post('/tables', [TableController::class, 'store']);
    Route::patch('/tables/{id}/status', [TableController::class, 'updateStatus']);
    Route::delete('/tables/{id}', [TableController::class, 'destroy']);

    // Order Checkout Endpoint
    Route::post('/orders/checkout', [OrderController::class, 'checkout']);

    // Sales Reports Endpoints
    Route::get('/reports/sales', [ReportController::class, 'sales']);
    Route::delete('/reports/clear', [ReportController::class, 'clearHistory']);
});
