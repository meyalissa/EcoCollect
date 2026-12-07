<?php

namespace Database\Seeders;

use App\Enums\UserRole;
use App\Enums\UserStatus;
use App\Models\User;
use Illuminate\Database\Seeder;

/**
 * Demo accounts. No passwords: in Phase 2 they sign in through the local
 * dev login (by e-mail); in Phase 3 through Firebase (linked via firebase_uid).
 * E-mails match the Phase 1 mock accounts.
 */
class UserSeeder extends Seeder
{
    public const USERS = [
        ['Nadia Azman', 'admin@ecocollect.my', '012-000 1001', UserRole::Admin],
        ['Aiman Hakim', 'operator@ecocollect.my', '012-000 2001', UserRole::Operator],
        ['Farid Iskandar', 'operator2@ecocollect.my', '012-000 2002', UserRole::Operator],
        ['Siti Mariam', 'operator3@ecocollect.my', '012-000 2003', UserRole::Operator],
        ['Melissa Hana', 'member@ecocollect.my', '012-000 3001', UserRole::Member],
        ['Daniel Lim', 'member2@ecocollect.my', '012-000 3002', UserRole::Member],
        ['Priya Raman', 'member3@ecocollect.my', '012-000 3003', UserRole::Member],
        ['Haziq Rahman', 'member4@ecocollect.my', '012-000 3004', UserRole::Member],
        ['Aisyah Zainal', 'member5@ecocollect.my', '012-000 3005', UserRole::Member],
    ];

    public function run(): void
    {
        foreach (self::USERS as [$name, $email, $phone, $role]) {
            $user = User::firstOrNew(['email' => $email]);
            $user->fill(['name' => $name, 'phone' => $phone]);
            $user->role = $role;
            $user->status = UserStatus::Active;
            $user->save();
        }
    }
}
