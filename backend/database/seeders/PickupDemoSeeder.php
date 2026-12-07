<?php

namespace Database\Seeders;

use App\Enums\PickupStatus;
use App\Enums\VerificationStatus;
use App\Models\Category;
use App\Models\PickupRequest;
use App\Models\Reward;
use App\Models\User;
use App\Services\PickupService;
use App\Services\RewardService;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;

/**
 * Drives demo pickups through the real services, so status history,
 * assignments, collection records, point awards and notifications are
 * produced exactly as the API would produce them. Time is moved back so
 * the timelines look realistic.
 */
class PickupDemoSeeder extends Seeder
{
    private const ADDRESSES = [
        'member@ecocollect.my' => ['No. 12, Jalan Demo 3/5, Seksyen 3, 40000 Shah Alam (demo address)', 3.0733, 101.5185],
        'member2@ecocollect.my' => ['No. 8, Jalan Contoh 9/3, Seksyen 9, 40100 Shah Alam (demo address)', 3.0802, 101.5254],
        'member3@ecocollect.my' => ['B-12-3, Residensi Demo, Seksyen 13, 40100 Shah Alam (demo address)', 3.0890, 101.5372],
        'member4@ecocollect.my' => ['No. 41, Jalan Sampel U1/46, Glenmarie, 40150 Shah Alam (demo address)', 3.0920, 101.5680],
        'member5@ecocollect.my' => ['No. 3, Jalan Ujian 2, Bukit Jelutong, 40150 Shah Alam (demo address)', 3.1050, 101.5330],
    ];

    public function run(PickupService $pickups, RewardService $rewards): void
    {
        if (PickupRequest::exists()) {
            $this->command?->warn('Pickup demo data already present — skipping. Use migrate:fresh --seed to rebuild.');

            return;
        }

        $now = Carbon::now()->toImmutable();
        $cat = Category::pluck('id', 'category_name');
        $u = User::pluck('id', 'email')->map(fn ($id) => User::find($id));
        $admin = $u['admin@ecocollect.my'];
        [$op1, $op2, $op3] = [$u['operator@ecocollect.my'], $u['operator2@ecocollect.my'], $u['operator3@ecocollect.my']];

        // [member, days ago, target, operator, items {category: kg}, actual {category: kg}|null, extra]
        $plan = [
            ['member@ecocollect.my', 30, 'completed', $op1, ['Plastic' => 4.0, 'Paper' => 3.0], ['Plastic' => 4.4, 'Paper' => 2.8]],
            ['member@ecocollect.my', 21, 'completed', $op2, ['Metal' => 2.5, 'Cardboard' => 3.0], ['Metal' => 2.2, 'Cardboard' => 3.5]],
            ['member@ecocollect.my', 4, 'collected', $op1, ['Plastic' => 2.5, 'Glass' => 2.0], ['Plastic' => 2.6, 'Glass' => 1.8]],
            ['member@ecocollect.my', 2, 'assigned', $op1, ['Paper' => 5.0], null],
            ['member@ecocollect.my', 1, 'approved', null, ['Cardboard' => 4.0], null],
            ['member@ecocollect.my', 0, 'pending', null, ['Electronics' => 2.0], null],
            ['member2@ecocollect.my', 25, 'completed', $op3, ['Glass' => 6.0], ['Glass' => 5.5]],
            ['member2@ecocollect.my', 12, 'rejected', null, ['Plastic' => 2.0], null, 'Address is outside the current service area (demo).'],
            ['member3@ecocollect.my', 9, 'cancelled', null, ['Paper' => 3.0], null, 'Changed my mind — will drop off at a centre.'],
            ['member3@ecocollect.my', 3, 'assigned', $op2, ['Plastic' => 3.0, 'Metal' => 1.0], null],
            ['member4@ecocollect.my', 1, 'pending', null, ['Cardboard' => 6.0], null],
            ['member4@ecocollect.my', 15, 'verification_rejected', $op3, ['Metal' => 3.0], ['Metal' => 0.6], 'Collected material was mostly general waste (demo).'],
            ['member5@ecocollect.my', 18, 'completed', $op1, ['Electronics' => 3.5], ['Electronics' => 3.2]],
        ];

        foreach ($plan as $row) {
            [$email, $daysAgo, $target, $operator, $items, $actual] = $row;
            $extra = $row[6] ?? null;
            $member = $u[$email];
            [$address, $lat, $lng] = self::ADDRESSES[$email];
            $start = Carbon::instance($now->subDays($daysAgo)->setTime(9, 15));

            $this->at($start);
            $pickup = $pickups->create($member, [
                'collection_address' => $address,
                'latitude' => $lat,
                'longitude' => $lng,
                'preferred_date' => $start->copy()->addDays(2)->toDateString(),
                'preferred_time' => '10:00 AM – 12:00 PM',
                'notes' => '[Demo] Sample request.',
                'items' => collect($items)->map(fn ($kg, $c) => ['category_id' => $cat[$c], 'estimated_weight' => $kg])->values()->all(),
                'images' => ['https://placehold.co/600x400/png?text=Demo+recyclables'],
            ]);

            if ($target === 'pending') {
                continue;
            }
            if ($target === 'cancelled') {
                $this->at($start->copy()->addHours(3));
                $pickups->changeStatus($pickup, PickupStatus::Cancelled, $member, $extra);

                continue;
            }

            $this->at($start->copy()->addHours(2));
            if ($target === 'rejected') {
                $pickups->changeStatus($pickup, PickupStatus::Rejected, $admin, $extra);

                continue;
            }
            $pickups->changeStatus($pickup, PickupStatus::Approved, $admin);
            if ($target === 'approved') {
                continue;
            }

            $this->at($start->copy()->addHours(5));
            $pickups->assign($pickup->refresh(), $operator, $admin);
            if ($target === 'assigned') {
                continue;
            }

            $this->at($start->copy()->addDays(2)->setTime(10, 40));
            $record = $pickups->collect($pickup->refresh(), $operator, [
                'items' => collect($actual)->map(fn ($kg, $c) => ['category_id' => $cat[$c], 'actual_weight' => $kg])->values()->all(),
                'verification_notes' => '[Demo] Materials sorted and weighed on site.',
                'verification_image' => 'https://placehold.co/600x400/png?text=Demo+collection',
            ]);
            if ($target === 'collected') {
                continue;
            }

            $this->at($start->copy()->addDays(2)->setTime(15, 5));
            $pickups->verify(
                $record,
                $admin,
                $target === 'completed' ? VerificationStatus::Approved : VerificationStatus::Rejected,
                $target === 'completed' ? 'Weights confirmed.' : $extra,
            );
        }

        // Demo starting balance and a redemption for the main member account.
        $this->at(Carbon::instance($now->subDays(20)));
        $melissa = $u['member@ecocollect.my'];
        $rewards->adjust($melissa, 1000, '[Demo] Starting balance for testing');
        $this->at(Carbon::instance($now->subDays(6)));
        $rewards->redeem($melissa, Reward::where('reward_name', 'RM5 Recycling Voucher')->firstOrFail());

        Carbon::setTestNow();
    }

    private function at(Carbon $time): void
    {
        Carbon::setTestNow($time);
    }
}
