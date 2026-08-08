<?php

namespace Database\Seeders;

use App\Models\FoodItem;
use App\Models\RestaurantTable;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Seed Tables
        $tables = ['01', '02', '03', '04', '05', '06'];
        foreach ($tables as $num) {
            RestaurantTable::firstOrCreate(
                ['number' => $num],
                ['status' => 'available', 'guest_count' => 0, 'elapsed_minutes' => 0]
            );
        }

        // Seed Food Items
        $foods = [
            ['name' => 'សាច់គោអាំងប្រហុក', 'price' => 7.50, 'category' => 'សាច់គោអាំង (Grilled Steak)'],
            ['name' => 'សាច់គោពពុះទឹកកក', 'price' => 8.00, 'category' => 'សាច់គោអាំង (Grilled Steak)'],
            ['name' => 'ស៊ុបគោពិសេស', 'price' => 12.00, 'category' => 'ស៊ុប (Soups)'],
            ['name' => 'បាយឆាសាច់គោ', 'price' => 3.50, 'category' => 'បាយឆា (Fried Rice)'],
            ['name' => 'កូកាកូឡា', 'price' => 1.00, 'category' => 'ភេសជ្ជៈ (Beverages)'],
            ['name' => 'ស្រាបៀរអង្គរ', 'price' => 1.50, 'category' => 'ភេសជ្ជៈ (Beverages)'],
        ];

        foreach ($foods as $f) {
            FoodItem::firstOrCreate(['name' => $f['name']], $f);
        }
    }
}
