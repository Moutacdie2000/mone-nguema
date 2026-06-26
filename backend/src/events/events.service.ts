import { Injectable } from '@nestjs/common';
import { CalendarEvent, EventRecipient } from '@prisma/client';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';

/// Type d'un événement avec ses destinataires chargés (relation Prisma).
type EvenementAvecDestinataires = CalendarEvent & { recipients: EventRecipient[] };

@Injectable()
export class EventsService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /events?month=2026-05 — liste des événements du calendrier (snake_case).
  /// Le filtre `month` est appliqué au mieux : si fourni et valide (AAAA-MM),
  /// on borne sur startsAt entre le 1er du mois et le 1er du mois suivant.
  async lister(month?: string) {
    const where = this.bornesDuMois(month);
    const evenements = await this.prisma.calendarEvent.findMany({
      where,
      orderBy: { startsAt: 'asc' },
      include: { recipients: true },
    });
    return { events: evenements.map((e) => this.versEvenement(e)) };
  }

  /// POST /events — upsert d'un événement par id client (idempotent).
  /// Une 2ᵉ synchro du même id met à jour la ligne sans créer de doublon.
  async creer(dto: {
    id?: string;
    title: string;
    starts_at?: string;
    ends_at?: string;
    day?: number;
    where?: string;
    kind?: string;
    agenda?: string[];
  }) {
    const id = dto.id ?? `E-${Date.now() % 100000}`;
    const debut = dto.starts_at ? new Date(dto.starts_at) : new Date();
    const champs = {
      day: dto.day ?? debut.getUTCDate(),
      startsAt: debut,
      endsAt: dto.ends_at ? new Date(dto.ends_at) : null,
      title: dto.title,
      location: dto.where ?? null,
      kind: dto.kind ?? 'meeting',
      agenda: dto.agenda ?? [],
    };
    const evenement = await this.prisma.calendarEvent.upsert({
      where: { id },
      create: { id, ...champs },
      update: champs,
      include: { recipients: true },
    });
    return { event: this.versEvenement(evenement) };
  }

  /// DELETE /events/:id — supprime un événement (et ses destinataires en cascade).
  async supprimer(id: string) {
    const existant = await this.prisma.calendarEvent.findUnique({ where: { id } });
    if (!existant) throw Errors.notFound('Événement introuvable');
    await this.prisma.calendarEvent.delete({ where: { id } });
    return { deleted: true, id };
  }

  /// POST /events/:id/whatsapp/resend — marque les destinataires comme remis en file
  /// d'attente et renvoie le nombre de destinataires. L'envoi Twilio réel est ailleurs.
  async renvoyerWhatsapp(id: string) {
    const evenement = await this.prisma.calendarEvent.findUnique({
      where: { id },
      include: { recipients: true },
    });
    if (!evenement) throw Errors.notFound('Événement introuvable');

    // On remet tous les destinataires en file d'attente (delivery = queued) et on
    // horodate l'envoi WhatsApp sur l'événement. L'appel Twilio est traité ailleurs.
    const maintenant = new Date();
    await this.prisma.eventRecipient.updateMany({
      where: { eventId: id },
      data: { delivery: 'queued', readAt: null },
    });
    await this.prisma.calendarEvent.update({
      where: { id },
      data: { whatsappSentAt: maintenant },
    });

    return { accepted: true, recipients: evenement.recipients.length };
  }

  /// Calcule les bornes Prisma pour le filtre `month` (best-effort).
  /// Renvoie `undefined` si le mois est absent ou mal formé (aucun filtre).
  private bornesDuMois(month?: string) {
    if (!month) return undefined;
    const correspondance = /^(\d{4})-(\d{2})$/.exec(month);
    if (!correspondance) return undefined;

    const annee = Number(correspondance[1]);
    const mois = Number(correspondance[2]); // 1..12
    if (mois < 1 || mois > 12) return undefined;

    // Bornes UTC : du 1er du mois (inclus) au 1er du mois suivant (exclu).
    const debut = new Date(Date.UTC(annee, mois - 1, 1));
    const fin = new Date(Date.UTC(annee, mois, 1));
    return { startsAt: { gte: debut, lt: fin } };
  }

  /// Mappe un événement (avec destinataires) vers le contrat JSON snake_case.
  private versEvenement(e: EvenementAvecDestinataires) {
    return {
      id: e.id,
      day: e.day,
      starts_at: e.startsAt,
      ends_at: e.endsAt,
      title: e.title,
      where: e.location,
      kind: e.kind,
      agenda: e.agenda,
      recipients: e.recipients.map((r) => this.versDestinataire(r)),
      whatsapp_message_sid: e.whatsappMessageSid,
      whatsapp_sent_at: e.whatsappSentAt,
    };
  }

  /// Mappe un destinataire d'événement vers le contrat JSON snake_case.
  private versDestinataire(r: EventRecipient) {
    return {
      employee_id: r.employeeId,
      delivery: r.delivery,
      read_at: r.readAt,
    };
  }
}
