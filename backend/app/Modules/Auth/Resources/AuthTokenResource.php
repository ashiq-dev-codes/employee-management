<?php

declare(strict_types=1);

namespace App\Modules\Auth\Resources;

use App\Modules\Auth\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Laravel\Sanctum\NewAccessToken;

/**
 * The sign-in answer of spec §4: the plain-text token (shown only once), its expiry and the user.
 *
 * @property NewAccessToken $resource
 */
final class AuthTokenResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $token = $this->resource->accessToken;

        /** @var User $user */
        $user = $token->tokenable;

        return [
            'token' => $this->resource->plainTextToken,
            'token_type' => 'Bearer',
            'expires_at' => $token->expires_at?->toIso8601String(),
            'user' => new UserResource($user),
        ];
    }
}
