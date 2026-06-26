import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { WsAdapter } from '@nestjs/platform-ws';
import { AppModule } from './app.module';
import { AllExceptionsFilter } from './common/filters/all-exceptions.filter';

async function bootstrap(): Promise<void> {
  const app = await NestFactory.create(AppModule);
  // Préfixe global : l'app appelle API_BASE_URL=.../v1
  app.setGlobalPrefix('v1');
  // WebSocket brut (web_socket_channel côté Flutter) — pas socket.io.
  app.useWebSocketAdapter(new WsAdapter(app));
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }));
  app.useGlobalFilters(new AllExceptionsFilter());
  app.enableCors();
  const port = Number(process.env.PORT ?? 3000);
  // 0.0.0.0 : accessible depuis le Pixel 8 via l'IP LAN du Mac.
  await app.listen(port, '0.0.0.0');
}
void bootstrap();
