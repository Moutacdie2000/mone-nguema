import { Controller, Get } from '@nestjs/common';
import { Public } from './common/decorators/public.decorator';

@Controller()
export class AppController {
  /// GET /v1/health — sonde de disponibilité (publique).
  @Public()
  @Get('health')
  health() {
    return { status: 'ok', service: 'mone-nguema', at: new Date().toISOString() };
  }
}
