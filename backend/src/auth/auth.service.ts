import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { User } from '@prisma/client';
import * as bcrypt from 'bcryptjs';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
  ) {}

  /// POST /auth/login — vérifie l'e-mail + mot de passe (bcrypt), renvoie JWT + refresh.
  async login(email: string, password: string) {
    const user = await this.prisma.user.findUnique({
      where: { email: email.trim().toLowerCase() },
    });
    if (!user || !(await bcrypt.compare(password, user.passwordHash))) {
      throw Errors.authInvalid('Identifiants invalides');
    }
    return this.session(user);
  }

  /// POST /auth/refresh — renvoie un nouveau jeton d'accès.
  async refresh(refreshToken: string) {
    try {
      const payload = await this.jwt.verifyAsync<{ sub: string }>(refreshToken, {
        secret: this.config.get<string>('JWT_REFRESH_SECRET'),
      });
      const user = await this.prisma.user.findUnique({ where: { id: payload.sub } });
      if (!user) throw new Error('utilisateur introuvable');
      return { token: await this.accessToken(user), expires_in: 3600 };
    } catch {
      throw Errors.authInvalid('Refresh token invalide');
    }
  }

  private async session(user: User) {
    const refresh = await this.jwt.signAsync(
      { sub: user.id },
      {
        secret: this.config.get<string>('JWT_REFRESH_SECRET') ?? 'dev-refresh',
        expiresIn: 60 * 60 * 24 * 30, // 30 jours (en secondes)
      },
    );
    return {
      token: await this.accessToken(user),
      refresh_token: refresh,
      expires_in: 3600,
      user: {
        id: user.id,
        name: user.nom,
        initials: user.initiales,
        role: user.role,
        phone: user.telephone,
      },
    };
  }

  private accessToken(user: User): Promise<string> {
    return this.jwt.signAsync(
      { sub: user.id, role: user.role, nom: user.nom, initiales: user.initiales },
      {
        secret: this.config.get<string>('JWT_SECRET') ?? 'dev-secret',
        expiresIn: 3600, // 1 heure (en secondes)
      },
    );
  }
}
