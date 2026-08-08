<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RestaurantTable extends Model
{
    use HasFactory;

    protected $table = 'restaurant_tables';

    protected $fillable = [
        'number',
        'status', // 'available' or 'occupied'
        'guest_count',
        'elapsed_minutes',
        'current_order_id',
    ];

    protected $casts = [
        'guest_count' => 'integer',
        'elapsed_minutes' => 'integer',
    ];
}
