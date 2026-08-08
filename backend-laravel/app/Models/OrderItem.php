<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class OrderItem extends Model
{
    use HasFactory;

    protected $table = 'order_items';

    protected $fillable = [
        'order_id',
        'food_item_id',
        'name',
        'price',
        'qty',
        'subtotal',
        'notes',
    ];

    protected $casts = [
        'price' => 'float',
        'qty' => 'integer',
        'subtotal' => 'float',
    ];

    public function order()
    {
        return $this->belongsTo(Order::class, 'order_id');
    }
}
