<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

use App\Models\Product;

class ProductSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $products = [
            [
                'name' => 'Acrylic Standee Hoshimachi Suisei',
                'description' => 'Acrylic standee of Hololive VTuber Hoshimachi Suisei, size 15cm.',
                'price' => 150000,
                'stock' => 50,
                'image_url' => 'https://picsum.photos/seed/suisei/300/300',
            ],
            [
                'name' => 'Kamus Bahasa Jepang N3-N1',
                'description' => 'Complete Japanese vocabulary dictionary for JLPT N3 to N1 levels.',
                'price' => 85000,
                'stock' => 30,
                'image_url' => 'https://picsum.photos/seed/dictionary/300/300',
            ],
            [
                'name' => 'Mechanical Keyboard Gozaru Edition',
                'description' => 'Custom 75% mechanical keyboard with Gozaru thematic keycaps and tactile switches.',
                'price' => 650000,
                'stock' => 10,
                'image_url' => 'https://picsum.photos/seed/keyboard/300/300',
            ],
            [
                'name' => 'T-Shirt GozaruMart Official',
                'description' => '100% cotton official merchandise T-shirt from GozaruMart.',
                'price' => 120000,
                'stock' => 100,
                'image_url' => 'https://picsum.photos/seed/tshirt/300/300',
            ],
            [
                'name' => 'Gozaru Coffee Mug',
                'description' => 'Ceramic coffee mug with Gozaru logo, microwave safe.',
                'price' => 45000,
                'stock' => 40,
                'image_url' => 'https://picsum.photos/seed/mug/300/300',
            ],
        ];

        foreach ($products as $product) {
            Product::create($product);
        }
    }
}
