<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ReportController extends Controller
{
    public function sales(Request $request)
    {
        $orders = Order::with('items')->orderBy('id', 'desc')->get();

        $today = now()->startOfDay();
        $totalSalesToday = Order::where('created_at', '>=', $today)->sum('total_usd');

        // Best selling item calculation
        $bestSelling = OrderItem::select('name', DB::raw('SUM(qty) as total_qty'))
            ->groupBy('name')
            ->orderBy('total_qty', 'desc')
            ->first();

        $bestSellingName = $bestSelling ? "{$bestSelling->name} ({$bestSelling->total_qty})" : 'គ្មានព័ត៌មាន';

        return response()->json([
            'success' => true,
            'data' => [
                'orders' => $orders,
                'total_sales_today' => (float) $totalSalesToday,
                'total_orders' => $orders->count(),
                'best_selling_item' => $bestSellingName,
            ],
        ]);
    }

    public function clearHistory()
    {
        DB::transaction(function () {
            OrderItem::query()->delete();
            Order::query()->delete();
        });

        return response()->json([
            'success' => true,
            'message' => 'Sales history cleared successfully',
        ]);
    }
}
