<?php

namespace App\Http\Controllers\Api;

use App\Enums\RecordStatus;
use App\Exceptions\BusinessRuleException;
use App\Http\Controllers\Controller;
use App\Http\Resources\CategoryResource;
use App\Models\Category;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class CategoryController extends Controller
{
    /** Public. Admins may pass ?status=all to include inactive categories. */
    public function index(Request $request): JsonResponse
    {
        $includeInactive = $request->user()?->isAdmin() && $request->query('status') === 'all';

        $categories = Category::query()
            ->when(! $includeInactive, fn ($q) => $q->active())
            ->orderBy('category_name')
            ->get();

        return $this->ok(CategoryResource::collection($categories)->resolve($request));
    }

    public function show(Request $request, Category $category): JsonResponse
    {
        $this->abortIfHidden($request, $category->status);

        return $this->ok(new CategoryResource($category));
    }

    public function store(Request $request): JsonResponse
    {
        $category = Category::create($request->validate($this->rules()));

        return $this->created(new CategoryResource($category->refresh()), 'Category created.');
    }

    public function update(Request $request, Category $category): JsonResponse
    {
        $category->update($request->validate($this->rules($category)));

        return $this->ok(new CategoryResource($category), 'Category updated.');
    }

    public function destroy(Category $category): JsonResponse
    {
        if ($category->pickupItems()->exists()) {
            throw new BusinessRuleException('This category is used by pickup requests. Set it to inactive instead.');
        }
        $category->delete();

        return $this->ok(null, 'Category deleted.');
    }

    private function rules(?Category $category = null): array
    {
        $req = $category ? 'sometimes' : 'required';

        return [
            'category_name' => [$req, 'string', 'max:100', Rule::unique('categories', 'category_name')->ignore($category?->id)],
            'description' => ['nullable', 'string', 'max:1000'],
            'points_per_kg' => [$req, 'integer', 'min:0', 'max:10000'],
            'co2_saved_per_kg' => ['nullable', 'numeric', 'min:0', 'max:1000'],
            'icon' => ['nullable', 'string', 'max:100'],
            'status' => ['sometimes', Rule::in(RecordStatus::values())],
        ];
    }

    private function abortIfHidden(Request $request, RecordStatus $status): void
    {
        if ($status !== RecordStatus::Active && ! $request->user()?->isAdmin()) {
            abort(404);
        }
    }
}
