import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { Response } from 'express';

/// Transforme toute exception en enveloppe `{ error: { code, message, details } }`
/// attendue par `ApiException` du client Flutter.
@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  private readonly logger = new Logger('Exception');

  catch(exception: unknown, host: ArgumentsHost): void {
    const ctx = host.switchToHttp();
    const res = ctx.getResponse<Response>();

    let status = HttpStatus.INTERNAL_SERVER_ERROR;
    let code = 'INTERNAL';
    let message = 'Erreur interne du serveur';
    let details: Record<string, unknown> | undefined;

    if (exception instanceof HttpException) {
      status = exception.getStatus();
      const body = exception.getResponse();
      if (body && typeof body === 'object') {
        const b = body as Record<string, unknown>;
        if (Array.isArray(b.message)) {
          // Erreurs de ValidationPipe
          code = 'VALIDATION';
          message = (b.message as string[]).join(' · ');
        } else {
          code = (b.code as string) ?? this.codeFromStatus(status);
          message = (b.message as string) ?? exception.message;
        }
        details = b.details as Record<string, unknown> | undefined;
      } else {
        code = this.codeFromStatus(status);
        message = String(body);
      }
    } else {
      this.logger.error(exception instanceof Error ? exception.stack : String(exception));
    }

    res.status(status).json({
      error: { code, message, ...(details ? { details } : {}) },
    });
  }

  private codeFromStatus(status: number): string {
    switch (status) {
      case HttpStatus.UNAUTHORIZED:
        return 'AUTH_INVALID';
      case HttpStatus.FORBIDDEN:
        return 'AUTH_FORBIDDEN';
      case HttpStatus.NOT_FOUND:
        return 'NOT_FOUND';
      case HttpStatus.TOO_MANY_REQUESTS:
        return 'RATE_LIMIT';
      default:
        return 'ERROR';
    }
  }
}
