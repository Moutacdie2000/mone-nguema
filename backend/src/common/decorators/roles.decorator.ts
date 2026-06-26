import { SetMetadata } from '@nestjs/common';
import { Role } from '@prisma/client';

/// Restreint une route à certains rôles (appliqué par RolesGuard).
export const ROLES_KEY = 'roles';
export const Roles = (...roles: Role[]) => SetMetadata(ROLES_KEY, roles);
