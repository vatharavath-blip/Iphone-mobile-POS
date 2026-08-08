<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\RestaurantTable;
use Illuminate\Http\Request;

class TableController extends Controller
{
    public function index()
    {
        $tables = RestaurantTable::orderBy('id', 'asc')->get();
        return response()->json([
            'success' => true,
            'data' => $tables,
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'number' => 'required|string|unique:restaurant_tables,number',
        ]);

        $table = RestaurantTable::create([
            'number' => $validated['number'],
            'status' => 'available',
            'guest_count' => 0,
            'elapsed_minutes' => 0,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Table added successfully',
            'data' => $table,
        ], 201);
    }

    public function updateStatus(Request $request, $id)
    {
        $table = RestaurantTable::findOrFail($id);

        $validated = $request->validate([
            'status' => 'required|in:available,occupied',
            'guest_count' => 'nullable|integer',
            'elapsed_minutes' => 'nullable|integer',
        ]);

        $table->update([
            'status' => $validated['status'],
            'guest_count' => $validated['guest_count'] ?? ($validated['status'] === 'available' ? 0 : $table->guest_count),
            'elapsed_minutes' => $validated['elapsed_minutes'] ?? ($validated['status'] === 'available' ? 0 : $table->elapsed_minutes),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Table status updated successfully',
            'data' => $table,
        ]);
    }

    public function destroy($id)
    {
        $table = RestaurantTable::findOrFail($id);
        $table->delete();

        return response()->json([
            'success' => true,
            'message' => 'Table deleted successfully',
        ]);
    }
}
