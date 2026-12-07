<?php

use App\Exceptions\BusinessRuleException;
use App\Http\Middleware\AuthenticateApi;
use App\Http\Middleware\EnsureRole;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->alias([
            'api.auth' => AuthenticateApi::class,
            'role' => EnsureRole::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->dontReport(BusinessRuleException::class);

        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );

        // One envelope for every API error: { success:false, message, data:null, errors? }
        $exceptions->render(function (Throwable $e, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            $envelope = fn (int $status, string $message, array $extra = []) => response()->json(
                ['success' => false, 'message' => $message, 'data' => null] + $extra, $status
            );

            return match (true) {
                $e instanceof ValidationException => $envelope(422, $e->getMessage(), ['errors' => $e->errors()]),
                $e instanceof AuthenticationException => $envelope(401, $e->getMessage() ?: 'Unauthenticated.'),
                $e instanceof BusinessRuleException => $envelope($e->status, $e->getMessage()),
                $e instanceof HttpExceptionInterface => $envelope(
                    $e->getStatusCode(),
                    match ($e->getStatusCode()) {
                        404 => str_starts_with($e->getMessage(), 'No query results') || $e->getMessage() === ''
                            ? 'Resource not found.' : $e->getMessage(),
                        403 => $e->getMessage() === 'This action is unauthorized.' || $e->getMessage() === ''
                            ? 'You are not allowed to perform this action.' : $e->getMessage(),
                        405 => 'Method not allowed.',
                        429 => 'Too many requests. Please slow down.',
                        default => $e->getMessage() ?: 'Request failed.',
                    },
                ),
                default => $envelope(500, config('app.debug') ? $e->getMessage() : 'Server error.'),
            };
        });
    })->create();
