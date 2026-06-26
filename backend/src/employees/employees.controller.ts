import { Body, Controller, Get, HttpCode, Param, Post, Query } from '@nestjs/common';
import { Role } from '@prisma/client';
import { type AuthUser, CurrentUser } from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { PayslipQueryDto } from './dto/payslip-query.dto';
import { SendWhatsappDto } from './dto/send-whatsapp.dto';
import { EmployeesService } from './employees.service';

@Controller('employees')
export class EmployeesController {
  constructor(private readonly employees: EmployeesService) {}

  /// GET /employees — réservé admin/manager (un employé reçoit 403).
  @Get()
  @Roles(Role.admin, Role.manager)
  lister() {
    return this.employees.lister();
  }

  /// GET /employees/:id/payslip?month=AAAA-MM — fiche de paie calculée côté serveur.
  /// Pas de @Roles : tout utilisateur authentifié ; le contrôle « soi-même »
  /// pour les employés est appliqué dans le service.
  @Get(':id/payslip')
  fichePaie(
    @Param('id') id: string,
    @Query() query: PayslipQueryDto,
    @CurrentUser() utilisateur: AuthUser,
  ) {
    return this.employees.fichePaie(id, query.month, utilisateur);
  }

  /// POST /employees/:id/payslip/send-whatsapp — envoi de la fiche via WhatsApp.
  @Post(':id/payslip/send-whatsapp')
  @HttpCode(202)
  @Roles(Role.admin, Role.manager)
  envoyerWhatsapp(@Param('id') id: string, @Body() body: SendWhatsappDto) {
    return this.employees.envoyerWhatsapp(id, body.month);
  }

  /// POST /employees/payslips/generate?month=AAAA-MM — génère toutes les fiches du mois.
  @Post('payslips/generate')
  @HttpCode(202)
  @Roles(Role.admin, Role.manager)
  genererToutes(@Query() query: PayslipQueryDto) {
    return this.employees.genererToutes(query.month);
  }
}
