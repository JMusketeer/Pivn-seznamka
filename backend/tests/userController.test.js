import { jest, describe, beforeAll, beforeEach, afterAll, it, expect } from '@jest/globals';

// Mock console.error aby se nevypisovaly chyby během testů
const originalConsoleError = console.error;
beforeAll(() => {
  console.error = jest.fn();
});

afterAll(() => {
  console.error = originalConsoleError;
});

// Mock Prisma před importem
jest.unstable_mockModule('../lib/prisma.js', () => ({
  prisma: {
    user: {
      findUnique: jest.fn(),
      update: jest.fn(),
    },
    gender: {
      findUnique: jest.fn(),
    },
  },
}));

// Dynamické importy po mockování
const { default: request } = await import('supertest');
const { default: express } = await import('express');
const { getCurrentUser, updateProfile } = await import('../controllers/userController.js');
const { prisma } = await import('../lib/prisma.js');
const { default: jwt } = await import('jsonwebtoken');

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

// Připojíme routes s mock middleware
app.get('/api/user/me', mockAuthMiddleware, getCurrentUser);
app.put('/api/user/profile', mockAuthMiddleware, updateProfile);

describe('getUser test', () => {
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

describe('updateUser test', () => {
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
    it('měl by aktualizovat celý profil uživatele', async () => {
      // Arrange
      const updateData = {
        name: 'Petr',
        surname: 'Dvořák',
        faculty: 'FIS',
        field: 'Informatika',
        semester: 5,
        favBeer: 'Kozel',
        idGender: 1,
      };

      const mockGender = { id: 1, name: 'Muž' };
      const mockUpdatedUser = {
        email: 'test@vse.cz',
        ...updateData,
        gender: mockGender,
      };

      prisma.gender.findUnique.mockResolvedValue(mockGender);
      prisma.user.update.mockResolvedValue(mockUpdatedUser);

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.message).toBe('Profil byl úspěšně aktualizován.');
      expect(response.body.user).toEqual(mockUpdatedUser);
      expect(prisma.gender.findUnique).toHaveBeenCalledWith({ where: { id: 1 } });
      expect(prisma.user.update).toHaveBeenCalledWith({
        where: { email: 'test@vse.cz' },
        data: updateData,
        include: { gender: true },
      });
    });

    it('měl by aktualizovat jen některá pole profilu', async () => {
      // Arrange
      const updateData = {
        name: 'Karel',
        favBeer: 'Staropramen',
      };

      const mockUpdatedUser = {
        email: 'test@vse.cz',
        name: 'Karel',
        surname: 'Novák',
        faculty: 'FIS',
        field: 'Informatika',
        semester: 3,
        favBeer: 'Staropramen',
        idGender: 1,
        gender: { id: 1, name: 'Muž' },
      };

      prisma.user.update.mockResolvedValue(mockUpdatedUser);

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.user.name).toBe('Karel');
      expect(response.body.user.favBeer).toBe('Staropramen');
      expect(prisma.gender.findUnique).not.toHaveBeenCalled();
    });

    it('měl by aktualizovat volitelná pole na null hodnoty', async () => {
      // Arrange - pouze faculty, field, semester a favBeer mohou být null
      const updateData = {
        faculty: null,
        field: null,
        semester: null,
        favBeer: null,
      };

      const mockUpdatedUser = {
        email: 'test@vse.cz',
        name: 'Jan',
        surname: 'Novák',
        faculty: null,
        field: null,
        semester: null,
        favBeer: null,
        idGender: 1,
        gender: { id: 1, name: 'Muž' },
      };

      prisma.user.update.mockResolvedValue(mockUpdatedUser);

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.user.faculty).toBeNull();
      expect(response.body.user.favBeer).toBeNull();
    });
  });

  describe('Validační chyby', () => {
    it('měl by vrátit 400 když name je null', async () => {
      // Arrange
      const updateData = { name: null };

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Jméno nemůže být null.');
      expect(prisma.user.update).not.toHaveBeenCalled();
    });

    it('měl by vrátit 400 když surname je null', async () => {
      // Arrange
      const updateData = { surname: null };

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Příjmení nemůže být null.');
      expect(prisma.user.update).not.toHaveBeenCalled();
    });

    it('měl by vrátit 400 když idGender je null', async () => {
      // Arrange
      const updateData = { idGender: null };

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Gender nemůže být null.');
      expect(prisma.user.update).not.toHaveBeenCalled();
    });

    it('měl by vrátit 400 když idGender neexistuje v databázi', async () => {
      // Arrange
      const updateData = { idGender: 999 };
      prisma.gender.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Neplatná data. Gender s ID 999 neexistuje.');
      expect(prisma.user.update).not.toHaveBeenCalled();
    });

    it('měl by vrátit 400 když jméno je delší než 100 znaků', async () => {
      // Arrange
      const updateData = {
        name: 'a'.repeat(101),
      };

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Jméno může mít maximálně 100 znaků.');
      expect(prisma.user.update).not.toHaveBeenCalled();
    });

    it('měl by vrátit 400 když příjmení je delší než 100 znaků', async () => {
      // Arrange
      const updateData = {
        surname: 'b'.repeat(101),
      };

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Příjmení může mít maximálně 100 znaků.');
      expect(prisma.user.update).not.toHaveBeenCalled();
    });
  });

  describe('Autentizační chyby', () => {
    it('měl by vrátit 401 když token není poskytnut', async () => {
      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .send({ name: 'Test' });

      // Assert
      expect(response.status).toBe(401);
      expect(response.body.error).toBe('Token není poskytnut.');
      expect(prisma.user.update).not.toHaveBeenCalled();
    });

    it('měl by vrátit 403 když token je neplatný', async () => {
      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', 'Bearer invalid-token')
        .send({ name: 'Test' });

      // Assert
      expect(response.status).toBe(403);
      expect(response.body.error).toBe('Neplatný nebo expirovaný token.');
      expect(prisma.user.update).not.toHaveBeenCalled();
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze během aktualizace', async () => {
      // Arrange
      const updateData = { name: 'Test' };
      prisma.user.update.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });

    it('měl by vrátit 500 při chybě během validace gender', async () => {
      // Arrange
      const updateData = { idGender: 1 };
      prisma.gender.findUnique.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .put('/api/user/profile')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
      expect(prisma.user.update).not.toHaveBeenCalled();
    });
  });
});
