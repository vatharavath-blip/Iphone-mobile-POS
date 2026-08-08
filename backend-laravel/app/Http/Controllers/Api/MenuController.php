<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\FoodItem;
use Illuminate\Http\Request;

class MenuController extends Controller
{
    public function index()
    {
        $items = FoodItem::where('is_active', true)->orderBy('id', 'desc')->get();
        return response()->json([
            'success' => true,
            'data' => $items,
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'price' => 'required|numeric|min:0',
            'category' => 'required|string',
            'image_url' => 'nullable|string',
        ]);

        $item = FoodItem::create($validated);

        return response()->json([
            'success' => true,
            'message' => 'Food item created successfully',
            'data' => $item,
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $item = FoodItem::findOrFail($id);

        $validated = $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'price' => 'sometimes|required|numeric|min:0',
            'category' => 'sometimes|required|string',
            'image_url' => 'nullable|string',
        ]);

        $item->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Food item updated successfully',
            'data' => $item,
        ]);
    }

    public function destroy($id)
    {
        $item = FoodItem::findOrFail($id);
        $item->delete();

        return response()->json([
            'success' => true,
            'message' => 'Food item deleted successfully',
        ]);
    }
}
