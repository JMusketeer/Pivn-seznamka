import { jest, describe, beforeEach, beforeAll, afterAll, afterEach, it, expect } from '@jest/globals';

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
  PUB_VOTING_DEADLINE_HOUR: 17,
  PUB_VOTING_DEADLINE_MINUTE: 30,
}));

// Mock Prisma před importem
jest.unstable_mockModule('../lib/prisma.js', () => ({
  prisma: {
    pub: {
      create: jest.fn(),
      findMany: jest.fn(),
      findFirst: jest.fn(),
      findUnique: jest.fn(),
      update: jest.fn(),
    },
    pubVote: {
      create: jest.fn(),
      findUnique: jest.fn(),
      update: jest.fn(),
    },
    request: {
      findFirst: jest.fn(),
    },
    group: {
      findUnique: jest.fn(),
    },
    $transaction: jest.fn(),
  },
}));

// Dynamické importy po mockování
const { default: request } = await import('supertest');
const { default: express } = await import('express');
const {
  addPub,
  getPubs,
  votePub,
  getMyVote,
  changeVote
} = await import('../controllers/pubController.js');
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
app.post('/api/pub/add', mockAuthMiddleware, addPub);
app.get('/api/pub/get', mockAuthMiddleware, getPubs);
app.post('/api/pub/vote', mockAuthMiddleware, votePub);
app.get('/api/pub/my-vote', mockAuthMiddleware, getMyVote);
app.put('/api/pub/change-vote', mockAuthMiddleware, changeVote);

// Helper pro mockování času pomocí jest fake timers
const mockDate = (dateString) => {
  jest.useFakeTimers();
  jest.setSystemTime(new Date(dateString));
};

const restoreDate = () => {
  jest.useRealTimers();
};

describe('pubController - addPub()', () => {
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
    // Mockujeme čas na 15:00 UTC = 16:00 pražského času v zimě (před deadline 17:30)
    mockDate('2024-01-15T15:00:00.000Z');
  });

  afterEach(() => {
    restoreDate();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vytvořit pub s validním názvem', async () => {
      // Arrange
      const pubData = {
        name: 'U Fleku',
      };

      const mockUserRequest = {
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(mockUserRequest);
      prisma.group.findUnique.mockResolvedValue({ id: 1, lock: false });
      prisma.pub.findFirst.mockResolvedValue(null); // Žádný duplicitní pub

      const mockCreatedPub = {
        id: 1,
        name: 'U Fleku',
        idGroup: 1,
        votes: 0,
        group: { id: 1, lock: false },
      };

      prisma.pub.create.mockResolvedValue(mockCreatedPub);

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(201);
      expect(response.body.message).toBe('Hospoda byla úspěšně přidána.');
      expect(response.body.pub.name).toBe('U Fleku');
      expect(response.body.pub.votes).toBe(0);
      expect(prisma.pub.create).toHaveBeenCalledTimes(1);
    });

    it('měl by normalizovat whitespace v názvu', async () => {
      // Arrange
      const pubData = {
        name: '  U   Fleku  ',
      };

      const mockUserRequest = {
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(mockUserRequest);
      prisma.group.findUnique.mockResolvedValue({ id: 1, lock: false });
      prisma.pub.findFirst.mockResolvedValue(null);

      const mockCreatedPub = {
        id: 1,
        name: 'U Fleku',
        idGroup: 1,
        votes: 0,
        group: { id: 1 },
      };

      prisma.pub.create.mockResolvedValue(mockCreatedPub);

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(201);
      expect(prisma.pub.create).toHaveBeenCalledWith({
        data: {
          name: 'U Fleku',
          idGroup: 1,
          votes: 0,
        },
        include: {
          group: true,
        },
      });
    });
  });

  describe('Validační chyby', () => {
    it('měl by vrátit 400 když name není poskytnut', async () => {
      // Arrange
      const pubData = {};

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Název hospody je vyžadován.');
    });

    it('měl by vrátit 400 když name je prázdný string', async () => {
      // Arrange
      const pubData = { name: '' };

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Název hospody nesmí být prázdný.');
    });

    it('měl by vrátit 400 když name je pouze mezery', async () => {
      // Arrange
      const pubData = { name: '   ' };

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Název hospody nesmí být prázdný.');
    });

    it('měl by vrátit 400 když name je delší než 100 znaků', async () => {
      // Arrange
      const pubData = { name: 'A'.repeat(101) };

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Název hospody nesmí být delší než 100 znaků.');
    });

    it('měl by vrátit 400 když deadline pro přidávání hospod už prošel', async () => {
      // Arrange
      restoreDate();
      // Mockujeme čas na 18:00 UTC = 19:00 pražského času (po deadline 17:30)
      mockDate('2024-01-15T18:00:00.000Z');

      const pubData = { name: 'U Fleku' };

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Hospodu lze přidat pouze do');
    });

    it('měl by vrátit 404 když uživatel není v žádné skupině', async () => {
      // Arrange
      const pubData = { name: 'U Fleku' };

      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Pro dnešní den nejste v žádné skupině.');
    });

    it('měl by vrátit 404 když request nemá idGroup', async () => {
      // Arrange
      const pubData = { name: 'U Fleku' };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: null,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Pro dnešní den nejste v žádné skupině.');
    });

    it('měl by vrátit 400 když skupina neexistuje', async () => {
      // Arrange
      const pubData = { name: 'U Fleku' };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 999,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.group.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Skupina s ID 999 neexistuje');
    });

    it('měl by vrátit 400 když pub s tímto názvem již existuje', async () => {
      // Arrange
      const pubData = { name: 'U Fleku' };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.group.findUnique.mockResolvedValue({ id: 1 });
      prisma.pub.findFirst.mockResolvedValue({
        id: 1,
        name: 'U Fleku',
        idGroup: 1,
      });

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Hospoda s tímto názvem již existuje ve vaší skupině.');
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      const pubData = { name: 'U Fleku' };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.group.findUnique.mockResolvedValue({ id: 1 });
      prisma.pub.findFirst.mockResolvedValue(null);
      prisma.pub.create.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });

    it('měl by vrátit 400 při Prisma unique constraint violation', async () => {
      // Arrange
      const pubData = { name: 'U Fleku' };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.group.findUnique.mockResolvedValue({ id: 1 });
      prisma.pub.findFirst.mockResolvedValue(null);
      
      const prismaError = new Error('Unique constraint violation');
      prismaError.code = 'P2002';
      prisma.pub.create.mockRejectedValue(prismaError);

      // Act
      const response = await request(app)
        .post('/api/pub/add')
        .set('Authorization', `Bearer ${validToken}`)
        .send(pubData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Hospoda s tímto názvem již existuje.');
    });
  });
});

describe('pubController - getPubs()', () => {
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
    mockDate('2024-01-15T15:00:00.000Z');
  });

  afterEach(() => {
    restoreDate();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit seznam pubů pro skupinu uživatele', async () => {
      // Arrange
      const mockUserRequest = {
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(mockUserRequest);
      prisma.group.findUnique.mockResolvedValue({ id: 1 });

      const mockPubs = [
        { id: 1, name: 'U Fleku', idGroup: 1, votes: 5, group: { id: 1 } },
        { id: 2, name: 'U Medvídků', idGroup: 1, votes: 3, group: { id: 1 } },
        { id: 3, name: 'U Zlatého tygra', idGroup: 1, votes: 2, group: { id: 1 } },
      ];

      prisma.pub.findMany.mockResolvedValue(mockPubs);

      // Act
      const response = await request(app)
        .get('/api/pub/get')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.pubs).toHaveLength(3);
      expect(response.body.count).toBe(3);
      expect(response.body.names).toEqual(['U Fleku', 'U Medvídků', 'U Zlatého tygra']);
      expect(response.body.votes).toEqual([5, 3, 2]);
      expect(prisma.pub.findMany).toHaveBeenCalledWith({
        where: { idGroup: 1 },
        include: { group: true },
        orderBy: [
          { votes: 'desc' },
          { id: 'asc' },
        ],
      });
    });

    it('měl by vrátit prázdné pole když skupina nemá žádné puby', async () => {
      // Arrange
      const mockUserRequest = {
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(mockUserRequest);
      prisma.group.findUnique.mockResolvedValue({ id: 1 });
      prisma.pub.findMany.mockResolvedValue([]);

      // Act
      const response = await request(app)
        .get('/api/pub/get')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.pubs).toEqual([]);
      expect(response.body.count).toBe(0);
      expect(response.body.names).toEqual([]);
      expect(response.body.votes).toEqual([]);
    });

    it('měl by správně zpracovat null hodnoty v votes', async () => {
      // Arrange
      const mockUserRequest = {
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(mockUserRequest);
      prisma.group.findUnique.mockResolvedValue({ id: 1 });

      const mockPubs = [
        { id: 1, name: 'U Fleku', idGroup: 1, votes: null, group: { id: 1 } },
      ];

      prisma.pub.findMany.mockResolvedValue(mockPubs);

      // Act
      const response = await request(app)
        .get('/api/pub/get')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.votes).toEqual([0]);
    });
  });

  describe('Chybové scénáře', () => {
    it('měl by vrátit 404 když uživatel není v žádné skupině', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .get('/api/pub/get')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Pro dnešní den nejste v žádné skupině.');
    });

    it('měl by vrátit 400 když skupina neexistuje', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 999,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.group.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .get('/api/pub/get')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Skupina s ID 999 neexistuje');
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.group.findUnique.mockResolvedValue({ id: 1 });
      prisma.pub.findMany.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .get('/api/pub/get')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});

describe('pubController - votePub()', () => {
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
    mockDate('2024-01-15T15:00:00.000Z');
  });

  afterEach(() => {
    restoreDate();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by přidat hlas pro pub', async () => {
      // Arrange
      const voteData = { idPub: 1 };

      const mockUserRequest = {
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(mockUserRequest);

      const mockPub = {
        id: 1,
        name: 'U Fleku',
        idGroup: 1,
        votes: 3,
        group: { id: 1 },
      };

      prisma.pub.findUnique.mockResolvedValue(mockPub);

      // Uživatel ještě nehlasoval
      prisma.pubVote.findUnique.mockResolvedValue(null);

      const mockNewVote = {
        id: 1,
        idPub: 1,
        idGroup: 1,
        voterUser: 'test@vse.cz',
      };

      const mockUpdatedPub = {
        ...mockPub,
        votes: 4,
      };

      // Mock transakce
      prisma.$transaction.mockResolvedValue([mockNewVote, mockUpdatedPub]);

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.message).toBe('Hlas byl úspěšně přidán.');
      expect(response.body.pub.votes).toBe(4);
      expect(prisma.pubVote.findUnique).toHaveBeenCalledWith({
        where: {
          voterUser_idGroup: {
            voterUser: 'test@vse.cz',
            idGroup: 1,
          },
        },
        include: {
          pub: true,
        },
      });
      expect(prisma.$transaction).toHaveBeenCalledTimes(1);
    });

    it('měl by správně zpracovat null hodnotu v votes', async () => {
      // Arrange
      const voteData = { idPub: 1 };

      const mockUserRequest = {
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(mockUserRequest);

      const mockPub = {
        id: 1,
        name: 'U Fleku',
        idGroup: 1,
        votes: null,
        group: { id: 1 },
      };

      prisma.pub.findUnique.mockResolvedValue(mockPub);
      prisma.pubVote.findUnique.mockResolvedValue(null);

      const mockNewVote = {
        id: 1,
        idPub: 1,
        idGroup: 1,
        voterUser: 'test@vse.cz',
      };

      const mockUpdatedPub = {
        ...mockPub,
        votes: 1,
      };

      prisma.$transaction.mockResolvedValue([mockNewVote, mockUpdatedPub]);

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.pub.votes).toBe(1);
    });

    it('měl by zamítnout duplicitní hlasování', async () => {
      // Arrange
      const voteData = { idPub: 1 };

      const mockUserRequest = {
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      };

      prisma.request.findFirst.mockResolvedValue(mockUserRequest);

      const mockPub = {
        id: 1,
        name: 'U Fleku',
        idGroup: 1,
        votes: 5,
        group: { id: 1 },
      };

      prisma.pub.findUnique.mockResolvedValue(mockPub);

      // Uživatel už hlasoval
      const existingVote = {
        id: 1,
        idPub: 1,
        idGroup: 1,
        voterUser: 'test@vse.cz',
        pub: { id: 1, name: 'U Fleku' },
      };

      prisma.pubVote.findUnique.mockResolvedValue(existingVote);

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Již jste hlasovali pro hospodu "U Fleku"');
      expect(prisma.$transaction).not.toHaveBeenCalled();
    });
  });

  describe('Validační chyby', () => {
    it('měl by vrátit 400 když idPub není poskytnut', async () => {
      // Arrange
      const voteData = {};

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('ID hospody je vyžadováno.');
    });

    it('měl by vrátit 400 když idPub není číslo', async () => {
      // Arrange
      const voteData = { idPub: 'not-a-number' };

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('ID hospody musí být číslo.');
    });

    it('měl by vrátit 400 když idPub je záporné číslo', async () => {
      // Arrange
      const voteData = { idPub: -1 };

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('ID hospody musí být kladné číslo.');
    });

    it('měl by vrátit 400 když idPub je nula', async () => {
      // Arrange
      const voteData = { idPub: 0 };

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('ID hospody musí být kladné číslo.');
    });

    it('měl by vrátit 400 když deadline pro hlasování už prošel', async () => {
      // Arrange
      restoreDate();
      // Mockujeme čas na 18:00 UTC = 19:00 pražského času (po deadline 17:30)
      mockDate('2024-01-15T18:00:00.000Z');

      const voteData = { idPub: 1 };

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toContain('Hlasování je možné pouze do');
    });

    it('měl by vrátit 404 když uživatel není v žádné skupině', async () => {
      // Arrange
      const voteData = { idPub: 1 };

      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Pro dnešní den nejste v žádné skupině.');
    });

    it('měl by vrátit 404 když pub neexistuje', async () => {
      // Arrange
      const voteData = { idPub: 999 };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.pub.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toContain('Hospoda s ID 999 neexistuje');
    });

    it('měl by vrátit 400 když pub nepatří do skupiny uživatele', async () => {
      // Arrange
      const voteData = { idPub: 1 };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.pub.findUnique.mockResolvedValue({
        id: 1,
        name: 'U Fleku',
        idGroup: 2, // Jiná skupina
        votes: 3,
        group: { id: 2 },
      });

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Tato hospoda nepatří do vaší skupiny.');
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      const voteData = { idPub: 1 };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.pub.findUnique.mockResolvedValue({
        id: 1,
        name: 'U Fleku',
        idGroup: 1,
        votes: 3,
        group: { id: 1 },
      });

      prisma.pubVote.findUnique.mockResolvedValue(null);
      prisma.$transaction.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });

    it('měl by vrátit 404 při Prisma record not found error', async () => {
      // Arrange
      const voteData = { idPub: 1 };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.pub.findUnique.mockResolvedValue({
        id: 1,
        name: 'U Fleku',
        idGroup: 1,
        votes: 3,
        group: { id: 1 },
      });

      prisma.pubVote.findUnique.mockResolvedValue(null);

      const prismaError = new Error('Record not found');
      prismaError.code = 'P2025';
      prisma.$transaction.mockRejectedValue(prismaError);

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Hospoda nenalezena.');
    });

    it('měl by vrátit 400 při Prisma unique constraint violation', async () => {
      // Arrange
      const voteData = { idPub: 1 };

      prisma.request.findFirst.mockResolvedValue({
        emailUser: 'test@vse.cz',
        idGroup: 1,
        date: new Date('2024-01-15T00:00:00.000Z'),
      });

      prisma.pub.findUnique.mockResolvedValue({
        id: 1,
        name: 'U Fleku',
        idGroup: 1,
        votes: 3,
        group: { id: 1 },
      });

      prisma.pubVote.findUnique.mockResolvedValue(null);

      const prismaError = new Error('Unique constraint violation');
      prismaError.code = 'P2002';
      prisma.$transaction.mockRejectedValue(prismaError);

      // Act
      const response = await request(app)
        .post('/api/pub/vote')
        .set('Authorization', `Bearer ${validToken}`)
        .send(voteData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Již jste hlasovali ve své skupině.');
    });
  });
});
