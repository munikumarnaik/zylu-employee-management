<?php

namespace App\Http\Controllers;

use App\Http\Requests\EmployeeRequest;
use App\Http\Resources\EmployeeResource;
use App\Models\Employee;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;

class EmployeeController extends Controller
{
    public function index(): AnonymousResourceCollection
    {
        $employees = Employee::query()->orderBy('name')->orderBy('id')->get();
        $active = $employees->where('is_active', true)->count();

        return EmployeeResource::collection($employees)->additional([
            'meta' => [
                'summary' => [
                    'total' => $employees->count(),
                    'active' => $active,
                    'inactive' => $employees->count() - $active,
                    'highlighted' => $employees->filter->isHighlighted()->count(),
                ],
                'departments' => Employee::DEPARTMENTS,
            ],
        ]);
    }

    public function store(EmployeeRequest $request): EmployeeResource
    {
        // The insert and the generated employee code succeed or fail together.
        $employee = DB::transaction(fn () => Employee::create($request->validated()));

        return new EmployeeResource($employee);
    }

    public function show(Employee $employee): EmployeeResource
    {
        return new EmployeeResource($employee);
    }

    public function update(EmployeeRequest $request, Employee $employee): EmployeeResource
    {
        $employee->update($request->validated());

        return new EmployeeResource($employee);
    }

    public function destroy(Employee $employee): Response
    {
        $employee->delete();

        return response()->noContent();
    }
}
