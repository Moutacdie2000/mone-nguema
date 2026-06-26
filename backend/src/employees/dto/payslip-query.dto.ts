import { Matches } from 'class-validator';

/// Query de GET /employees/:id/payslip — mois au format AAAA-MM (ex. 2026-05).
export class PayslipQueryDto {
  @Matches(/^\d{4}-\d{2}$/, { message: 'month doit être au format AAAA-MM' })
  month!: string;
}
