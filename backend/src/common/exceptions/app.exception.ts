import { HttpException, HttpStatus } from '@nestjs/common';

/// Exception métier portant un `code` — sérialisée par AllExceptionsFilter
/// en `{ error: { code, message, details } }` (cf. docs/API_CONTRACTS.md).
export class AppException extends HttpException {
  constructor(
    public readonly code: string,
    message: string,
    status: HttpStatus = HttpStatus.BAD_REQUEST,
    public readonly details?: Record<string, unknown>,
  ) {
    super({ code, message, details }, status);
  }
}

/// Fabriques des erreurs documentées.
export const Errors = {
  authInvalid: (message = 'Session expirée ou identifiants invalides') =>
    new AppException('AUTH_INVALID', message, HttpStatus.UNAUTHORIZED),
  forbidden: (message = 'Accès restreint à votre rôle') =>
    new AppException('AUTH_FORBIDDEN', message, HttpStatus.FORBIDDEN),
  stockNotFound: (id: string) =>
    new AppException('STOCK_NOT_FOUND', 'Matière première introuvable', HttpStatus.NOT_FOUND, { id }),
  stockBelowZero: () =>
    new AppException('STOCK_BELOW_ZERO', 'Mouvement créant un solde négatif', HttpStatus.UNPROCESSABLE_ENTITY),
  payrollInvalid: () =>
    new AppException('PAYROLL_INVALID', 'Performance hors plage 0..200', HttpStatus.UNPROCESSABLE_ENTITY),
  whatsappRateLimit: () =>
    new AppException('WHATSAPP_RATE_LIMIT', 'Quota Twilio dépassé', HttpStatus.TOO_MANY_REQUESTS),
  whatsappInvalidTo: () =>
    new AppException('WHATSAPP_INVALID_TO', 'Numéro WhatsApp invalide', HttpStatus.BAD_REQUEST),
  notFound: (message = 'Ressource introuvable') =>
    new AppException('NOT_FOUND', message, HttpStatus.NOT_FOUND),
};
