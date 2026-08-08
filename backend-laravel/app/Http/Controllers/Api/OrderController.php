<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\RestaurantTable;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class OrderController extends Controller
{
    public function checkout(Request $request)
    {
        $validated = $request->validate([
            'table_id' => 'required|exists:restaurant_tables,id',
            'total_usd' => 'required|numeric|min:0',
            'items' => 'required|array|min:1',
            'items.*.food_item_id' => 'required|integer',
            'items.*.name' => 'required|string',
            'items.*.price' => 'required|numeric',
            'items.*.qty' => 'required|integer|min:1',
            'items.*.notes' => 'nullable|string',
        ]);

        return DB::transaction(function () use ($validated) {
            $table = RestaurantTable::findOrFail($validated['table_id']);
            $totalUsd = $validated['total_usd'];
            $totalKhr = round($totalUsd * 4100, 2);

            // 1. Create Order
            $order = Order::create([
                'table_id' => $table->id,
                'table_number' => $table->number,
                'total_usd' => $totalUsd,
                'total_khr' => $totalKhr,
                'status' => 'completed',
            ]);

            // 2. Create Order Items
            foreach ($validated['items'] as $itemData) {
                $subtotal = $itemData['price'] * $itemData['qty'];
                OrderItem::create([
                    'order_id' => $order->id,
                    'food_item_id' => $itemData['food_item_id'],
                    'name' => $itemData['name'],
                    'price' => $itemData['price'],
                    'qty' => $itemData['qty'],
                    'subtotal' => $subtotal,
                    'notes' => $itemData['notes'] ?? null,
                ]);
            }

            // 3. Mark Table as Available
            $table->update([
                'status' => 'available',
                'guest_count' => 0,
                'elapsed_minutes' => 0,
                'current_order_id' => null,
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Checkout processed successfully',
                'data' => $order->load('items'),
            ], 201);
        });
    }
}
