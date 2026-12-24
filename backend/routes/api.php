<?php

use App\Http\Controllers\EmployeeController;
use Illuminate\Support\Facades\Route;

Route::apiResource('employees', EmployeeController::class)
    ->missing(fn () => response()->json(['message' => 'Employee not found.'], 404));
