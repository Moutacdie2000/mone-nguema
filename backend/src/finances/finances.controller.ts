import { Body, Controller, Get, HttpCode, Post, Query } from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CreateFinanceDto } from './dto/create-finance.dto';
import { PeriodQueryDto } from './dto/period-query.dto';
import { FinancesService } from './finances.service';

/// Finances — réservé aux rôles admin et manager (verrouillé pour employee,
/// cf. docs/RBAC.md). Le RolesGuard global renvoie 403 sinon.
@Controller('finances')
@Roles(Role.admin, Role.manager)
export class FinancesController {
  constructor(private readonly finances: FinancesService) {}

  /// GET /finances/period?months=6 — aperçu mensuel revenus/dépenses/solde.
  @Get('period')
  period(@Query() query: PeriodQueryDto) {
    return this.finances.apercu(query.months);
  }

  /// POST /finances/period — nouvelle écriture mensuelle (admin uniquement).
  @Post('period')
  @HttpCode(201)
  @Roles(Role.admin)
  creer(@Body() dto: CreateFinanceDto) {
    return this.finances.creer(dto);
  }
}
