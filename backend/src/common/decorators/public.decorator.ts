import { SetMetadata } from '@nestjs/common';

/// Marque une route comme publique (ignore le JwtAuthGuard global).
export const IS_PUBLIC_KEY = 'isPublic';
export const Public = () => SetMetadata(IS_PUBLIC_KEY, true);
