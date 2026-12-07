<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * DEMONSTRATION DATA ONLY. People, phone numbers and home addresses are
     * fictitious placeholders; centre records are marked "[Demo]".
     */
    public function run(): void
    {
        $this->call([
            UserSeeder::class,
            CatalogueSeeder::class,
            RewardSeeder::class,
            PickupDemoSeeder::class,
        ]);
    }
}
