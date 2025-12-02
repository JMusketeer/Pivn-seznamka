import { PrismaClient } from '@prisma/client';

// Vytvoříme globální proměnnou pro uložení instance Prisma klienta.
// To zabrání vytváření nových připojení při každém "hot-reloadu" ve vývoji.
const globalForPrisma = globalThis;

export const prisma =
  globalForPrisma.prisma ??
  new PrismaClient();

if (process.env.NODE_ENV !== 'production') globalForPrisma.prisma = prisma;