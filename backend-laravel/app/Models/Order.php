<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    use HasFactory;

    protected $table = 'orders';

    protected $fillable = [
        'table_id',
        'table_number',
        'total_usd',
        'total_khr',
        'status', // 'completed' or 'cancelled'
    ];

    protected $casts = [
        'total_usd' => 'float',
        'total_khr' => 'float',
    ];

    public function items()
    {
        return $this->hasMany(OrderItem::class, 'order_id');
    }
}
