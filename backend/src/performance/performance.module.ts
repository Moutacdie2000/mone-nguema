import { Module } from '@nestjs/common';
import { EmployeeProfileController } from './employee-profile.controller';
import { PerformanceController } from './performance.controller';
import { PerformanceService } from './performance.service';

/// Module Performances — classement (/performance/leaderboard), profil employé
/// et attribution de badges (/employees/:id/profile, /employees/:id/award).
@Module({
  controllers: [PerformanceController, EmployeeProfileController],
  providers: [PerformanceService],
})
export class PerformanceModule {}
