import { jest, describe, it, expect, beforeEach, beforeAll } from '@jest/globals';
import request from 'supertest';
import express from 'express';
import jwt from 'jsonwebtoken';

// Mock Prisma
jest.unstable_mockModule('../lib/prisma.js', () => ({
  prisma: {
    user: {
      findUnique: jest.fn(),
    },
  },
}));

const { getCurrentUser } = await import('../controllers/userController.js');
const { prisma } = await import('../lib/prisma.js');

// Vytvoříme testovací Express aplikaci
const app = express();
app.use(express.json());

// Mock middleware pro authenticateToken
const mockAuthMiddleware = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'Token není poskytnut.' });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'test-secret');
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(403).json({ error: 'Neplatný nebo expirovaný token.' });
  }
};

// Připojíme route s mock middleware
app.get('/api/user/me', mockAuthMiddleware, getCurrentUser);

describe('GET /api/user/me - getCurrentUser', () => {
  let validToken;

  beforeAll(() => {
    // Vytvoříme validní testovací token
    validToken = jwt.sign(
      { email: 'test@vse.cz' },
      process.env.JWT_SECRET || 'test-secret',
      { expiresIn: '1h' }
    );
  });

  beforeEach(() => {
    // Vyčistíme všechny mocky před každým testem
    jest.clearAllMocks();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit uživatele s status 200 když je token validní', async () => {
      // Arrange - připravíme mock data
      const mockUser = {
        email: 'test@vse.cz',
        name: 'Jan',
        surname: 'Novák',
        faculty: 'FIS',
        field: 'Informatika',
        semester: 3,
        favBeer: 'Pilsner',
        idGender: 1,
        gender: {
          id: 1,
          name: 'Muž',
        },
      };

      prisma.user.findUnique.mockResolvedValue(mockUser);

      // Act - zavoláme endpoint
      const response = await request(app)
        .get('/api/user/me')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert - ověříme výsledek
      expect(response.status).toBe(200);
      expect(response.body).toEqual(mockUser);
      expect(prisma.user.findUnique).toHaveBeenCalledWith({
        where: { email: 'test@vse.cz' },
        include: { gender: true },
      });
      expect(prisma.user.findUnique).toHaveBeenCalledTimes(1);
    });

    it('měl by vrátit uživatele i bez gender dat', async () => {
      // Arrange
      const mockUser = {
        email: 'test@vse.cz',
        name: 'Jana',
        surname: 'Nováková',
        faculty: null,
        field: null,
        semester: null,
        favBeer: null,
        idGender: null,
        gender: null,
      };

      prisma.user.findUnique.mockResolvedValue(mockUser);

      // Act
      const response = await request(app)
        .get('/api/user/me')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual(mockUser);
      expect(response.body.gender).toBeNull();
    });
  });

  describe('Chybové scénáře', () => {
    it('měl by vrátit 404 když uživatel neexistuje v databázi', async () => {
      // Arrange
      prisma.user.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .get('/api/user/me')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(404);
      expect(response.body).toEqual({ error: 'Uživatel nenalezen.' });
    });

    it('měl by vrátit 401 když token není poskytnut', async () => {
      // Act
      const response = await request(app).get('/api/user/me');

      // Assert
      expect(response.status).toBe(401);
      expect(response.body).toEqual({ error: 'Token není poskytnut.' });
      expect(prisma.user.findUnique).not.toHaveBeenCalled();
    });

    it('měl by vrátit 403 když token je neplatný', async () => {
      // Act
      const response = await request(app)
        .get('/api/user/me')
        .set('Authorization', 'Bearer invalid-token-xyz');

      // Assert
      expect(response.status).toBe(403);
      expect(response.body).toEqual({ error: 'Neplatný nebo expirovaný token.' });
      expect(prisma.user.findUnique).not.toHaveBeenCalled();
    });

    it('měl by vrátit 403 když token je expirovaný', async () => {
      // Arrange - vytvoříme token který už expiroval
      const expiredToken = jwt.sign(
        { email: 'test@vse.cz' },
        process.env.JWT_SECRET || 'test-secret',
        { expiresIn: '-1h' } // Token expirovaný před hodinou
      );

      // Act
      const response = await request(app)
        .get('/api/user/me')
        .set('Authorization', `Bearer ${expiredToken}`);

      // Assert
      expect(response.status).toBe(403);
      expect(response.body).toEqual({ error: 'Neplatný nebo expirovaný token.' });
    });

    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.user.findUnique.mockRejectedValue(new Error('Database connection failed'));

      // Act
      const response = await request(app)
        .get('/api/user/me')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body).toEqual({
        error: 'Při zpracování požadavku nastala interní chyba serveru.'
      });
    });
  });
});
