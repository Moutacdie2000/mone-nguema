import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { APP_GUARD } from '@nestjs/core';
import { AppController } from './app.controller';
import { AuthModule } from './auth/auth.module';
import { ChatRestModule } from './chat/chat.module';
import { JwtAuthGuard } from './common/guards/jwt-auth.guard';
import { RolesGuard } from './common/guards/roles.guard';
import { DashboardModule } from './dashboard/dashboard.module';
import { EmployeesModule } from './employees/employees.module';
import { EventsModule } from './events/events.module';
import { FinancesModule } from './finances/finances.module';
import { NotificationsModule } from './notifications/notifications.module';
import { PerformanceModule } from './performance/performance.module';
import { PrismaModule } from './prisma/prisma.module';
import { ProductionModule } from './production/production.module';
import { SearchModule } from './search/search.module';
import { StockModule } from './stock/stock.module';
import { StoresModule } from './stores/stores.module';
import { SyncModule } from './sync/sync.module';
import { TypesModule } from './types/types.module';
import { UsersModule } from './users/users.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    PrismaModule,
    AuthModule,
    StoresModule,
    StockModule,
    FinancesModule,
    EmployeesModule,
    EventsModule,
    ChatRestModule,
    DashboardModule,
    PerformanceModule,
    ProductionModule,
    SearchModule,
    NotificationsModule,
    UsersModule,
    TypesModule,
    SyncModule,
  ],
  controllers: [AppController],
  providers: [
    { provide: APP_GUARD, useClass: JwtAuthGuard },
    { provide: APP_GUARD, useClass: RolesGuard },
  ],
})
export class AppModule {}
