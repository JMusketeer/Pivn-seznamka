import { jest, describe, beforeEach, beforeAll, afterAll, it, expect } from '@jest/globals';

// Mock console.error aby se nevypisovaly chyby během testů
const originalConsoleError = console.error;
beforeAll(() => {
  console.error = jest.fn();
});

afterAll(() => {
  console.error = originalConsoleError;
});

// Mock system variables
jest.unstable_mockModule('../systemVariables.js', () => ({
  REQUEST_DEADLINE_HOUR: 10,
  REQUEST_DEADLINE_MINUTE: 30,
  ARRIVAL_TIME_WINDOW_HOURS: 2,
  PUB_VOTING_DEADLINE_HOUR: 12,
  PUB_VOTING_DEADLINE_MINUTE: 0,
}));

// Mock Prisma před importem
jest.unstable_mockModule('../lib/prisma.js', () => ({
  prisma: {
    request: {
      findFirst: jest.fn(),
      create: jest.fn(),
      update: jest.fn(),
      delete: jest.fn(),
    },
    user: {
      findUnique: jest.fn(),
    },
    location: {
      findUnique: jest.fn(),
    },
    language: {
      findUnique: jest.fn(),
    },
  },
}));

// Dynamické importy po mockování
const { default: request } = await import('supertest');
const { default: express } = await import('express');
const {
  createRequest,
  getRequest,
  deleteRequest,
  updateRequest,
  setArrivalTime,
  getArrivalTime
} = await import('../controllers/requestController.js');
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

// Připojíme routes
app.post('/api/request', mockAuthMiddleware, createRequest);
app.get('/api/request', mockAuthMiddleware, getRequest);
app.delete('/api/request', mockAuthMiddleware, deleteRequest);
app.put('/api/request', mockAuthMiddleware, updateRequest);
app.post('/api/request/arrival-time', mockAuthMiddleware, setArrivalTime);
app.get('/api/request/arrival-time', mockAuthMiddleware, getArrivalTime);

// Helper pro mockování času pomocí jest fake timers
const mockDate = (dateString) => {
  jest.useFakeTimers();
  jest.setSystemTime(new Date(dateString));
};

const restoreDate = () => {
  jest.useRealTimers();
};

describe('requestController - createRequest()', () => {
  let validToken;

  beforeAll(() => {
    validToken = jwt.sign(
      { email: 'test@vse.cz' },
      process.env.JWT_SECRET || 'test-secret',
      { expiresIn: '1h' }
    );
  });

  beforeEach(() => {
    jest.clearAllMocks();
    // Mockujeme čas na 6:00 UTC = 7:00 pražského času v zimě (před deadline 10:30)
    mockDate('2024-01-15T06:00:00.000Z');
  });

  afterEach(() => {
    restoreDate();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vytvořit request se všemi povinnými poli', async () => {
      // Arrange
      const requestData = {
        sameGender: false,
        numOfPeople: 2,
        numOfBeers: 3,
        idLocation: 1,
        idPreferredLanguage: 1,
      };

      prisma.request.findFirst.mockResolvedValue(null); // Žádný existující request
      prisma.location.findUnique.mockResolvedValue({ id: 1, name: 'Žižkov' });
      prisma.language.findUnique.mockResolvedValue({ id: 1, name: 'Čeština' });

      const mockCreatedRequest = {
        id: 1,
        ...requestData,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        idGroup: null,
        location: { id: 1, name: 'Žižkov' },
      };

      prisma.request.create.mockResolvedValue(mockCreatedRequest);

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(201);
      expect(response.body.message).toBe('Request byl úspěšně vytvořen.');
      expect(response.body.request.id).toBe(1);
      expect(response.body.request.emailUser).toBe('test@vse.cz');
      expect(response.body.request.date).toBe('2024-01-15T00:00:00.000Z'); // JSON serializuje Date na string
      expect(prisma.request.create).toHaveBeenCalledTimes(1);
    });

    it('měl by vytvořit request s null hodnotami pro volitelná pole', async () => {
      // Arrange
      const requestData = {
        sameGender: false,
        numOfPeople: null,
        numOfBeers: null,
        idLocation: null,
        idPreferredLanguage: null,
      };

      prisma.request.findFirst.mockResolvedValue(null);

      const mockCreatedRequest = {
        id: 1,
        ...requestData,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        idGroup: null,
        location: null,
      };

      prisma.request.create.mockResolvedValue(mockCreatedRequest);

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(201);
      expect(response.body.request.numOfPeople).toBeNull();
      expect(response.body.request.idLocation).toBeNull();
    });

    it('měl by vytvořit request s sameGender=true když uživatel má pohlaví', async () => {
      // Arrange
      const requestData = {
        sameGender: true,
        numOfPeople: 2,
      };

      prisma.request.findFirst.mockResolvedValue(null);
      prisma.user.findUnique.mockResolvedValue({ idGender: 1 });

      const mockCreatedRequest = {
        id: 1,
        sameGender: true,
        numOfPeople: 2,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        idGroup: null,
      };

      prisma.request.create.mockResolvedValue(mockCreatedRequest);

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(201);
      expect(prisma.user.findUnique).toHaveBeenCalledWith({
        where: { email: 'test@vse.cz' },
        select: { idGender: true },
      });
    });
  });

  describe('Validační chyby', () => {
    it('měl by vrátit 400 když sameGender není poskytnut', async () => {
      // Arrange
      const requestData = {
        numOfPeople: 2,
      };

      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Preference stejného pohlaví je vyžadována.');
      expect(prisma.request.create).not.toHaveBeenCalled();
    });

    it('měl by vrátit 400 když numOfPeople není 1, 2 nebo 3', async () => {
      // Arrange
      const requestData = {
        sameGender: false,
        numOfPeople: 5,
      };

      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Počet lidí musí být hodnota 1, 2 nebo 3.');
    });

    it('měl by vrátit 400 když numOfBeers není 1, 2 nebo 3', async () => {
      // Arrange
      const requestData = {
        sameGender: false,
        numOfBeers: 10,
      };

      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Počet piv musí být hodnota 1, 2 nebo 3.');
    });

    it('měl by vrátit 400 když lokace neexistuje', async () => {
      // Arrange
      const requestData = {
        sameGender: false,
        idLocation: 999,
      };

      prisma.request.findFirst.mockResolvedValue(null);
      prisma.location.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Neplatná data. Lokace s ID 999 neexistuje.');
    });

    it('měl by vrátit 400 když preferovaný jazyk neexistuje', async () => {
      // Arrange
      const requestData = {
        sameGender: false,
        idPreferredLanguage: 999,
      };

      prisma.request.findFirst.mockResolvedValue(null);
      prisma.language.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Neplatný preferovaný jazyk.');
    });

    it('měl by vrátit 400 když sameGender=true ale uživatel nemá pohlaví', async () => {
      // Arrange
      const requestData = {
        sameGender: true,
      };

      prisma.request.findFirst.mockResolvedValue(null);
      prisma.user.findUnique.mockResolvedValue({ idGender: null });

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Preference stejného pohlaví je dostupná pouze pro uživatele, kteří uvedli své pohlaví.');
    });
  });

  describe('Časové kontroly', () => {
    it('měl by vrátit 400 když už existuje request pro dnešní den', async () => {
      // Arrange
      const requestData = {
        sameGender: false,
      };

      prisma.request.findFirst.mockResolvedValue({ id: 1 }); // Existující request

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Už máte request pro dnešní den');
    });

    it('měl by vrátit 400 když je po deadline', async () => {
      // Arrange
      restoreDate();
      mockDate('2024-01-15T10:00:00.000Z'); // 11:00 pražského času, po deadline 10:30

      const requestData = {
        sameGender: false,
      };

      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Request lze vytvořit pouze do');
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      const requestData = {
        sameGender: false,
      };

      prisma.request.findFirst.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .post('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(requestData);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});

describe('requestController - getRequest()', () => {
  let validToken;

  beforeAll(() => {
    validToken = jwt.sign(
      { email: 'test@vse.cz' },
      process.env.JWT_SECRET || 'test-secret',
      { expiresIn: '1h' }
    );
  });

  beforeEach(() => {
    jest.clearAllMocks();
    mockDate('2024-01-15T06:00:00.000Z');
  });

  afterEach(() => {
    restoreDate();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit request uživatele', async () => {
      // Arrange
      const mockRequest = {
        id: 1,
        numOfPeople: 2,
        numOfBeers: 3,
        sameGender: false,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        location: { id: 1, name: 'Žižkov' },
      };

      prisma.request.findFirst.mockResolvedValue(mockRequest);

      // Act
      const response = await request(app)
        .get('/api/request')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.request.id).toBe(1);
      expect(response.body.request.emailUser).toBe('test@vse.cz');
      expect(response.body.request.date).toBe('2024-01-15T00:00:00.000Z');
    });

    it('měl by vrátit null když request neexistuje', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .get('/api/request')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.request).toBeNull();
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.request.findFirst.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .get('/api/request')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});

describe('requestController - deleteRequest()', () => {
  let validToken;

  beforeAll(() => {
    validToken = jwt.sign(
      { email: 'test@vse.cz' },
      process.env.JWT_SECRET || 'test-secret',
      { expiresIn: '1h' }
    );
  });

  beforeEach(() => {
    jest.clearAllMocks();
    mockDate('2024-01-15T06:00:00.000Z');
  });

  afterEach(() => {
    restoreDate();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by smazat request uživatele', async () => {
      // Arrange
      const mockRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(mockRequest);
      prisma.request.delete.mockResolvedValue(mockRequest);

      // Act
      const response = await request(app)
        .delete('/api/request')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.message).toBe('Request byl úspěšně smazán.');
      expect(prisma.request.delete).toHaveBeenCalledWith({
        where: { id: 1 },
      });
    });
  });

  describe('Chybové scénáře', () => {
    it('měl by vrátit 404 když request neexistuje', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .delete('/api/request')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Pro dnešní den nemáte žádný request.');
      expect(prisma.request.delete).not.toHaveBeenCalled();
    });

    it('měl by vrátit 400 když je po deadline', async () => {
      // Arrange
      restoreDate();
      mockDate('2024-01-15T10:00:00.000Z'); // 11:00 pražského času

      // Act
      const response = await request(app)
        .delete('/api/request')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Request lze smazat pouze do');
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.request.findFirst.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .delete('/api/request')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});

describe('requestController - updateRequest()', () => {
  let validToken;

  beforeAll(() => {
    validToken = jwt.sign(
      { email: 'test@vse.cz' },
      process.env.JWT_SECRET || 'test-secret',
      { expiresIn: '1h' }
    );
  });

  beforeEach(() => {
    jest.clearAllMocks();
    mockDate('2024-01-15T06:00:00.000Z');
  });

  afterEach(() => {
    restoreDate();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by aktualizovat všechna pole requestu', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      const updateData = {
        numOfPeople: 2,
        numOfBeers: 3,
        idLocation: 1,
        sameGender: false,
        idPreferredLanguage: 1,
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);
      prisma.location.findUnique.mockResolvedValue({ id: 1, name: 'Žižkov' });
      prisma.language.findUnique.mockResolvedValue({ id: 1, name: 'Čeština' });

      const mockUpdatedRequest = {
        ...existingRequest,
        ...updateData,
        location: { id: 1, name: 'Žižkov' },
      };

      prisma.request.update.mockResolvedValue(mockUpdatedRequest);

      // Act
      const response = await request(app)
        .put('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.message).toBe('Request byl úspěšně aktualizován.');
      expect(response.body.request.id).toBe(1);
      expect(response.body.request.numOfPeople).toBe(2);
      expect(response.body.request.date).toBe('2024-01-15T00:00:00.000Z');
    });

    it('měl by aktualizovat jen některá pole', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      const updateData = {
        numOfPeople: 3,
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);
      prisma.request.update.mockResolvedValue({
        ...existingRequest,
        numOfPeople: 3,
      });

      // Act
      const response = await request(app)
        .put('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.request.numOfPeople).toBe(3);
    });

    it('měl by nastavit pole na null', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      const updateData = {
        idLocation: null,
        numOfPeople: null,
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);
      prisma.request.update.mockResolvedValue({
        ...existingRequest,
        ...updateData,
      });

      // Act
      const response = await request(app)
        .put('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send(updateData);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.request.idLocation).toBeNull();
      expect(response.body.request.numOfPeople).toBeNull();
    });
  });

  describe('Validační chyby', () => {
    it('měl by vrátit 400 když request neexistuje', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .put('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ numOfPeople: 2 });

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Pro dnešní den nemáte žádný request.');
    });

    it('měl by vrátit 400 když nejsou poskytnuty žádné údaje', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);

      // Act
      const response = await request(app)
        .put('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send({});

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Nebyly poskytnuty žádné údaje k aktualizaci.');
    });

    it('měl by vrátit 400 když sameGender je null', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);

      // Act
      const response = await request(app)
        .put('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ sameGender: null });

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Preference stejného pohlaví nemůže být null.');
    });

    it('měl by vrátit 400 když lokace neexistuje', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);
      prisma.location.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .put('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ idLocation: 999 });

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Neplatná data. Lokace s ID 999 neexistuje.');
    });

    it('měl by vrátit 400 když je po deadline', async () => {
      // Arrange
      restoreDate();
      mockDate('2024-01-15T10:00:00.000Z'); // 11:00 pražského času

      // Act
      const response = await request(app)
        .put('/api/request')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ numOfPeople: 2 });

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Request lze upravit pouze do');
    });
  });
});

describe('requestController - setArrivalTime()', () => {
  let validToken;

  beforeAll(() => {
    validToken = jwt.sign(
      { email: 'test@vse.cz' },
      process.env.JWT_SECRET || 'test-secret',
      { expiresIn: '1h' }
    );
  });

  beforeEach(() => {
    jest.clearAllMocks();
    mockDate('2024-01-15T11:30:00.000Z'); // 12:30 pražského času, v časovém okně 12:00-14:00
  });

  afterEach(() => {
    restoreDate();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by nastavit čas příchodu', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        idGroup: 1, // Uživatel je v groupě
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);
      prisma.request.update.mockResolvedValue({
        ...existingRequest,
        arrivalTime: new Date('2024-01-15T13:00:00.000Z'),
      });

      // Act
      const response = await request(app)
        .post('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ arrivalTime: '13:00' });

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.message).toBe('Čas příchodu byl úspěšně nastaven.');
    });

    it('měl by akceptovat čas ve formátu HH:mm:ss', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        idGroup: 1,
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);
      prisma.request.update.mockResolvedValue(existingRequest);

      // Act
      const response = await request(app)
        .post('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ arrivalTime: '13:30:45' });

      // Assert
      expect(response.status).toBe(200);
    });
  });

  describe('Validační chyby', () => {
    it('měl by vrátit 404 když request neexistuje', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ arrivalTime: '13:00' });

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Pro dnešní den nemáte žádný request.');
    });

    it('měl by vrátit 400 když uživatel není v groupě', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        idGroup: null, // Není v groupě
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);

      // Act
      const response = await request(app)
        .post('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ arrivalTime: '13:00' });

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Čas příchodu lze zapsat pouze po přiřazení do skupiny.');
    });

    it('měl by vrátit 400 když arrivalTime není poskytnut', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        idGroup: 1,
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);

      // Act
      const response = await request(app)
        .post('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`)
        .send({});

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Čas příchodu je vyžadován.');
    });

    it('měl by vrátit 400 když formát času je neplatný', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        idGroup: 1,
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);

      // Act
      const response = await request(app)
        .post('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ arrivalTime: '25:99' });

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Neplatný formát času příchodu');
    });

    it('měl by vrátit 400 když čas není v časovém okně', async () => {
      // Arrange
      const existingRequest = {
        id: 1,
        emailUser: 'test@vse.cz',
        date: new Date('2024-01-15T00:00:00.000Z'),
        idGroup: 1,
      };

      prisma.request.findFirst.mockResolvedValue(existingRequest);

      // Act - čas 10:00 je před oknem 12:00-14:00
      const response = await request(app)
        .post('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`)
        .send({ arrivalTime: '10:00' });

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Čas příchodu musí být v časovém okně');
    });
  });
});

describe('requestController - getArrivalTime()', () => {
  let validToken;

  beforeAll(() => {
    // 1. Vygenerujeme token
    validToken = jwt.sign(
      { email: 'test@vse.cz' },
      process.env.JWT_SECRET || 'test-secret',
      { expiresIn: '1h' }
    );


    // Pokud findMany není nadefinované (undefined), vytvoříme z něj mock funkci.
    if (!prisma.request.findMany) {
      prisma.request.findMany = jest.fn();
    }
    // Zajistíme, že i findFirst je mock
    if (!prisma.request.findFirst) {
      prisma.request.findFirst = jest.fn();
    }
  });

  beforeEach(() => {
    jest.clearAllMocks();
    mockDate('2024-01-15T11:30:00.000Z');
  });

  afterEach(() => {
    restoreDate();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit seznam časů skupiny včetně času uživatele', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue({
        id: 1,
        idGroup: 10,
      });

      prisma.request.findMany.mockResolvedValue([
        {
          emailUser: 'test@vse.cz',
          arrivalTime: new Date('2024-01-15T12:30:00.000Z'),
        },
        {
          emailUser: 'kolega@vse.cz',
          arrivalTime: new Date('2024-01-15T07:00:00.000Z'),
        }
      ]);

      // Act
      const response = await request(app)
        .get('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toHaveProperty('groupArrivals');
      expect(response.body.groupArrivals).toHaveLength(2);

      const myRecord = response.body.groupArrivals.find(r => r.email === 'test@vse.cz');
      expect(myRecord.arrivalTime).toBe('13:30');
      expect(myRecord.isMe).toBe(true);
    });

    it('měl by vrátit null u času, pokud arrivalTime není nastaven', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue({
        id: 1,
        idGroup: 10,
      });

      prisma.request.findMany.mockResolvedValue([
        {
          emailUser: 'test@vse.cz',
          arrivalTime: null,
        }
      ]);

      // Act
      const response = await request(app)
        .get('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.groupArrivals[0].arrivalTime).toBeNull();
    });
  });

  describe('Chybové scénáře', () => {
    it('měl by vrátit 404 když request pro uživatele neexistuje', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .get('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Pro dnešní den nemáte žádný request.');
      expect(prisma.request.findMany).not.toHaveBeenCalled();
    });

    it('měl by vrátit 400 když uživatel není v groupě', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue({
        id: 1,
        idGroup: null, 
      });

      // Act
      const response = await request(app)
        .get('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Nejste ještě přiřazeni do skupiny.');
      expect(prisma.request.findMany).not.toHaveBeenCalled();
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze (při druhém volání)', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue({ id: 1, idGroup: 10 });
      prisma.request.findMany.mockRejectedValue(new Error('Database fetch error'));

      // Act
      const response = await request(app)
        .get('/api/request/arrival-time')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});