<?php

namespace Database\Seeders;

use App\Enums\RecordStatus;
use App\Models\Category;
use App\Models\RecyclingCentre;
use Illuminate\Database\Seeder;

/** Categories (rates match the Phase 1 app) and demo recycling centres. */
class CatalogueSeeder extends Seeder
{
    private const CATEGORIES = [
        // name, points/kg, CO2 kg saved per kg, icon, description
        ['Plastic', 20, 1.5, 'plastic', 'PET bottles, HDPE containers and clean plastic packaging.'],
        ['Paper', 15, 0.9, 'paper', 'Newspapers, magazines, office paper and books.'],
        ['Glass', 10, 0.3, 'glass', 'Bottles and jars, rinsed and without lids.'],
        ['Metal', 30, 4.0, 'metal', 'Aluminium cans, tins and small scrap metal.'],
        ['Electronics', 50, 2.5, 'electronics', 'Phones, chargers, small appliances and cables.'],
        ['Cardboard', 12, 0.8, 'cardboard', 'Flattened, dry boxes and packaging board.'],
    ];

    private const CENTRES = [
        ['Shah Alam Community Recycling Hub', 'Jalan Plumbum 7/102, Seksyen 7, 40000 Shah Alam, Selangor', 3.0738, 101.4990,
            'Mon–Sat, 8:00 AM – 6:00 PM', ['Plastic', 'Paper', 'Metal', 'Cardboard']],
        ['GreenCycle Buy-Back Centre', 'Jalan Utarid U5/12, Seksyen U5, 40150 Shah Alam, Selangor', 3.1013, 101.5065,
            'Daily, 9:00 AM – 7:00 PM', ['Plastic', 'Glass', 'Metal', 'Paper']],
        ['E-Waste Collection Point i-City', 'Persiaran Multimedia, i-City, Seksyen 7, 40000 Shah Alam, Selangor', 3.0652, 101.4848,
            'Mon–Fri, 10:00 AM – 8:00 PM', ['Electronics', 'Metal']],
        ['Klang Valley Paper & Board Depot', 'Jalan Kebun Nenas, Seksyen 32, 40460 Shah Alam, Selangor', 3.0254, 101.5163,
            'Mon–Sat, 8:30 AM – 5:30 PM', ['Paper', 'Cardboard']],
        ['Setia Alam Eco Drop-Off', 'Jalan Setia Prima, Setia Alam, 40170 Shah Alam, Selangor', 3.1095, 101.4615,
            'Daily, 7:00 AM – 9:00 PM', ['Plastic', 'Glass', 'Paper', 'Cardboard', 'Metal']],
        ['Petaling Jaya Green Point', 'Jalan Templer, Seksyen 52, 46050 Petaling Jaya, Selangor', 3.0950, 101.6440,
            'Tue–Sun, 9:00 AM – 5:00 PM', ['Plastic', 'Paper', 'Glass', 'Electronics']],
    ];

    public function run(): void
    {
        $ids = [];
        foreach (self::CATEGORIES as [$name, $points, $co2, $icon, $description]) {
            $ids[$name] = Category::updateOrCreate(
                ['category_name' => $name],
                ['points_per_kg' => $points, 'co2_saved_per_kg' => $co2, 'icon' => $icon,
                    'description' => $description, 'status' => RecordStatus::Active],
            )->id;
        }

        foreach (self::CENTRES as $i => [$name, $address, $lat, $lng, $hours, $categories]) {
            $centre = RecyclingCentre::updateOrCreate(['centre_name' => $name], [
                'description' => '[Demo] Demonstration record for EcoCollect testing — not an official facility listing.',
                'address' => $address,
                'latitude' => $lat,
                'longitude' => $lng,
                'phone' => sprintf('03-0000 %04d', 1001 + $i),
                'opening_hours' => $hours,
                'status' => RecordStatus::Active,
            ]);
            $centre->categories()->sync(array_map(fn ($c) => $ids[$c], $categories));
        }
    }
}
