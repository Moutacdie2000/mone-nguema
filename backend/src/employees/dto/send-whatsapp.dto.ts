import { Matches } from 'class-validator';

/// Corps de POST /employees/:id/payslip/send-whatsapp — mois ciblé (AAAA-MM).
export class SendWhatsappDto {
  @Matches(/^\d{4}-\d{2}$/, { message: 'month doit être au format AAAA-MM' })
  month!: string;
}
