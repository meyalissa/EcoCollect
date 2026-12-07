<?php

namespace App\Http\Controllers\Api;

use App\Enums\RecordStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\RecyclingCentreResource;
use App\Models\RecyclingCentre;
use App\Rules\ImageReference;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class RecyclingCentreController extends Controller
{
    /**
     * Public. Filters: ?search=, ?category_id= or ?category=<name>,
     * ?lat=&lng= (adds distance_km and sorts nearest first).
     */
    public function index(Request $request): JsonResponse
    {
        $request->validate([
            'search' => ['nullable', 'string', 'max:100'],
            'category_id' => ['nullable', 'integer'],
            'category' => ['nullable', 'string', 'max:100'],
            'lat' => ['nullable', 'numeric', 'between:-90,90', 'required_with:lng'],
            'lng' => ['nullable', 'numeric', 'between:-180,180', 'required_with:lat'],
        ]);
        $includeInactive = $request->user()?->isAdmin() && $request->query('status') === 'all';

        $centres = RecyclingCentre::query()
            ->with('categories')
            ->when(! $includeInactive, fn ($q) => $q->active())
            ->when($request->query('search'), fn ($q, $s) => $q->where(fn ($w) => $w
                ->where('centre_name', 'like', "%{$s}%")->orWhere('address', 'like', "%{$s}%")))
            ->when($request->query('category_id'), fn ($q, $id) => $q->whereHas('categories', fn ($c) => $c->whereKey($id)))
            ->when($request->query('category'), fn ($q, $name) => $q->whereHas('categories', fn ($c) => $c->where('category_name', $name)))
            ->orderBy('centre_name')
            ->get();

        if ($request->filled(['lat', 'lng'])) {
            $lat = (float) $request->query('lat');
            $lng = (float) $request->query('lng');
            $centres->each(fn ($c) => $c->distance_km = round($this->haversine($lat, $lng, $c->latitude, $c->longitude), 2));
            $centres = $centres->sortBy('distance_km')->values();
        }

        return $this->ok(RecyclingCentreResource::collection($centres)->resolve($request));
    }

    public function show(Request $request, RecyclingCentre $centre): JsonResponse
    {
        if ($centre->status !== RecordStatus::Active && ! $request->user()?->isAdmin()) {
            abort(404);
        }

        return $this->ok(new RecyclingCentreResource($centre->load('categories')));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate($this->rules());
        $centre = DB::transaction(function () use ($data) {
            $centre = RecyclingCentre::create($data);
            $centre->categories()->sync($data['category_ids'] ?? []);

            return $centre;
        });

        return $this->created(new RecyclingCentreResource($centre->refresh()->load('categories')), 'Centre created.');
    }

    public function update(Request $request, RecyclingCentre $centre): JsonResponse
    {
        $data = $request->validate($this->rules($centre));
        DB::transaction(function () use ($centre, $data) {
            $centre->update($data);
            if (array_key_exists('category_ids', $data)) {
                $centre->categories()->sync($data['category_ids']);
            }
        });

        return $this->ok(new RecyclingCentreResource($centre->load('categories')), 'Centre updated.');
    }

    public function destroy(RecyclingCentre $centre): JsonResponse
    {
        $centre->delete();

        return $this->ok(null, 'Centre deleted.');
    }

    private function rules(?RecyclingCentre $centre = null): array
    {
        $req = $centre ? 'sometimes' : 'required';

        return [
            'centre_name' => [$req, 'string', 'max:255'],
            'description' => ['nullable', 'string', 'max:2000'],
            'address' => [$req, 'string', 'max:500'],
            'latitude' => [$req, 'numeric', 'between:-90,90'],
            'longitude' => [$req, 'numeric', 'between:-180,180'],
            'phone' => ['nullable', 'string', 'max:30'],
            'opening_hours' => ['nullable', 'string', 'max:255'],
            'image_url' => ['nullable', new ImageReference],
            'status' => ['sometimes', Rule::in(RecordStatus::values())],
            'category_ids' => ['sometimes', 'array'],
            'category_ids.*' => ['integer', 'distinct', 'exists:categories,id'],
        ];
    }

    private function haversine(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $r = 6371.0;
        $dLat = deg2rad($lat2 - $lat1);
        $dLng = deg2rad($lng2 - $lng1);
        $a = sin($dLat / 2) ** 2 + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;

        return 2 * $r * asin(min(1, sqrt($a)));
    }
}
