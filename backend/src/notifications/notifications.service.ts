import { Injectable } from '@nestjs/common';
import { Notification } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class NotificationsService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /notifications — liste groupée par jour relatif + compteurs total/non lus.
  async lister() {
    const notifications = await this.prisma.notification.findMany({
      orderBy: { at: 'desc' },
    });

    const total = notifications.length;
    const unread = notifications.filter((n) => !n.read).length;

    return {
      total,
      unread,
      groups: this.grouperParJour(notifications),
    };
  }

  /// POST /notifications/mark-all-read — marque toutes les notifications comme lues.
  async toutMarquerLu(): Promise<void> {
    await this.prisma.notification.updateMany({
      where: { read: false },
      data: { read: true },
    });
  }

  /// Répartit les notifications dans les buckets 'Aujourd'hui', 'Hier', 'Plus tôt'.
  /// L'ordre des notifications (at desc) est préservé à l'intérieur de chaque groupe ;
  /// les groupes vides ne sont pas renvoyés.
  private grouperParJour(notifications: Notification[]) {
    const labels = ["Aujourd'hui", 'Hier', 'Plus tôt'] as const;
    const buckets = new Map<string, ReturnType<typeof this.versItem>[]>();

    for (const notif of notifications) {
      const label = this.libelleJour(notif.at);
      const items = buckets.get(label) ?? [];
      items.push(this.versItem(notif));
      buckets.set(label, items);
    }

    return labels
      .filter((label) => buckets.has(label))
      .map((label) => ({ label, items: buckets.get(label)! }));
  }

  /// Détermine le bucket relatif d'une date par rapport à minuit du jour courant.
  private libelleJour(at: Date): string {
    const minuitAujourdHui = new Date();
    minuitAujourdHui.setHours(0, 0, 0, 0);

    const minuitNotif = new Date(at);
    minuitNotif.setHours(0, 0, 0, 0);

    const ecartJours = Math.round(
      (minuitAujourdHui.getTime() - minuitNotif.getTime()) /
        (1000 * 60 * 60 * 24),
    );

    if (ecartJours <= 0) return "Aujourd'hui";
    if (ecartJours === 1) return 'Hier';
    return 'Plus tôt';
  }

  /// Mappe une notification vers le contrat JSON snake_case (at en ISO string).
  private versItem(n: Notification) {
    return {
      id: n.id,
      kind: n.kind,
      title: n.title,
      subtitle: n.subtitle,
      tag: n.tag,
      read: n.read,
      at: n.at.toISOString(),
    };
  }
}
