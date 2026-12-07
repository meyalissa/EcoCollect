<?php

namespace Database\Seeders;

use App\Enums\RecordStatus;
use App\Enums\RewardType;
use App\Models\Reward;
use Illuminate\Database\Seeder;

/** Reward catalogue (matches the Phase 1 app). Partners are fictitious. */
class RewardSeeder extends Seeder
{
    private const REWARDS = [
        ['RM5 Recycling Voucher', 'Cash top-up at any EcoCollect partner buy-back centre.', RewardType::RecyclingVoucher, 'EcoCollect Partner Centres', 500, 120],
        ['Free Bulky Pickup Pass', 'One free doorstep pickup for bulky items.', RewardType::RecyclingVoucher, 'EcoCollect', 600, 60],
        ['Beeswax Food Wraps', 'Set of three reusable food wraps.', RewardType::Lifestyle, 'Hijau Living Co. (demo)', 700, 50],
        ['Bamboo Cutlery Set', 'Reusable bamboo cutlery in a cotton pouch.', RewardType::Merchandise, 'Hijau Living Co. (demo)', 800, 35],
        ['Herb Garden Starter Kit', 'Seeds, pots and compost for a balcony herb garden.', RewardType::Lifestyle, 'Taman Kita (demo)', 900, 40],
        ['RM10 Grocery Voucher', 'Grocery voucher at partner stores.', RewardType::ShoppingVoucher, 'FreshMart (demo)', 1000, 80],
        ['Insulated Steel Bottle', '500 ml EcoCollect stainless steel bottle.', RewardType::Merchandise, 'EcoCollect Store', 1200, 20],
        ['RM20 Shopping Voucher', 'Use online or in-store at partner lifestyle retailers.', RewardType::ShoppingVoucher, 'Kedai Lestari (demo)', 1800, 30],
        ['Reusable Tote Bag', 'Limited edition tote — currently out of stock.', RewardType::Merchandise, 'EcoCollect Store', 300, 0],
    ];

    public function run(): void
    {
        foreach (self::REWARDS as [$name, $description, $type, $partner, $points, $qty]) {
            Reward::updateOrCreate(['reward_name' => $name], [
                'description' => $description,
                'reward_type' => $type,
                'partner' => $partner,
                'points_required' => $points,
                'quantity_available' => $qty,
                'status' => RecordStatus::Active,
            ]);
        }
    }
}
