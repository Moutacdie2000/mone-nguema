import { Global, Module } from '@nestjs/common';
import { PrismaService } from './prisma.service';

/// Module Prisma global : PrismaService injectable partout.
@Global()
@Module({
  providers: [PrismaService],
  exports: [PrismaService],
})
export class PrismaModule {}
