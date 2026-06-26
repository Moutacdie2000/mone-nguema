import { Controller, Get, HttpCode, Post } from '@nestjs/common';
import { NotificationsService } from './notifications.service';

@Controller('notifications')
export class NotificationsController {
  constructor(private readonly notifications: NotificationsService) {}

  /// GET /notifications — liste groupée par jour. Tous les rôles peuvent lire.
  @Get()
  lister() {
    return this.notifications.lister();
  }

  /// POST /notifications/mark-all-read — marque tout comme lu. Réponse vide (204).
  @Post('mark-all-read')
  @HttpCode(204)
  toutMarquerLu() {
    return this.notifications.toutMarquerLu();
  }
}
