import { jest, describe, beforeEach, beforeAll, afterAll, it, expect } from '@jest/globals';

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
    report: {
      create: jest.fn(),
      findMany: jest.fn(),
      findFirst: jest.fn(),
    },
    reportList: {
      findMany: jest.fn(),
      findUnique: jest.fn(),
    },
    user: {
      findUnique: jest.fn(),
    },
    group: {
      findUnique: jest.fn(),
    },
    request: {
      findFirst: jest.fn(),
    },
  },
}));

// Dynamické importy po mockování
const { default: request } = await import('supertest');
const { default: express } = await import('express');
const {
  createReport,
  getMyReports,
  getReportList,
  getUserReportWeight
} = await import('../controllers/reportController.js');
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
app.post('/api/report/create', mockAuthMiddleware, createReport);
app.get('/api/report/my-reports', mockAuthMiddleware, getMyReports);
app.get('/api/report/list', getReportList);
app.post('/api/report/user-weight', getUserReportWeight);

describe('reportController - createReport()', () => {
  let validToken;

  beforeAll(() => {
    validToken = jwt.sign(
      { email: 'reporter@vse.cz' },
      process.env.JWT_SECRET || 'test-secret',
      { expiresIn: '1h' }
    );
  });

  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vytvořit report', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reported@vse.cz',
        idReportList: 1,
        idGroup: 1,
      };

      prisma.user.findUnique.mockResolvedValue({ email: 'reported@vse.cz' });
      prisma.reportList.findUnique.mockResolvedValue({ id: 1, name: 'Nevhodné chování' });
      prisma.group.findUnique.mockResolvedValue({ id: 1 });

      // Mock pro ověření členství v groupě
      prisma.request.findFirst
        .mockResolvedValueOnce({ emailUser: 'reporter@vse.cz', idGroup: 1 }) // reporter
        .mockResolvedValueOnce({ emailUser: 'reported@vse.cz', idGroup: 1 }); // reported

      prisma.report.findFirst.mockResolvedValue(null); // Žádný existující report

      const mockCreatedReport = {
        id: 1,
        reportedUser: 'reported@vse.cz',
        reporterUser: 'reporter@vse.cz',
        idReportList: 1,
        idGroup: 1,
        reportList: { id: 1, name: 'Nevhodné chování' },
        group: { id: 1 },
      };

      prisma.report.create.mockResolvedValue(mockCreatedReport);

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(201);
      expect(response.body.message).toBe('Report byl úspěšně vytvořen.');
      expect(response.body.report.reportedUser).toBe('reported@vse.cz');
      expect(prisma.report.create).toHaveBeenCalledTimes(1);
    });
  });

  describe('Validační chyby', () => {
    it('měl by vrátit 400 když reportedUser není poskytnut', async () => {
      // Arrange
      const reportData = {
        idReportList: 1,
        idGroup: 1,
      };

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Email nahlášeného uživatele je vyžadován.');
      expect(prisma.report.create).not.toHaveBeenCalled();
    });

    it('měl by vrátit 400 když idReportList není poskytnut', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reported@vse.cz',
        idGroup: 1,
      };

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Důvod nahlášení je vyžadován.');
    });

    it('měl by vrátit 400 když idGroup není poskytnut', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reported@vse.cz',
        idReportList: 1,
      };

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('ID skupiny je vyžadováno.');
    });

    it('měl by vrátit 400 když uživatel nahlásí sám sebe', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reporter@vse.cz', // Stejný jako reporter
        idReportList: 1,
        idGroup: 1,
      };

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Nemůžete nahlásit sami sebe.');
    });

    it('měl by vrátit 400 když nahlášený uživatel neexistuje', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'nonexistent@vse.cz',
        idReportList: 1,
        idGroup: 1,
      };

      prisma.user.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Uživatel s emailem nonexistent@vse.cz neexistuje.');
    });

    it('měl by vrátit 400 když důvod nahlášení neexistuje', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reported@vse.cz',
        idReportList: 999,
        idGroup: 1,
      };

      prisma.user.findUnique.mockResolvedValue({ email: 'reported@vse.cz' });
      prisma.reportList.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Důvod nahlášení s ID 999 neexistuje.');
    });

    it('měl by vrátit 400 když skupina neexistuje', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reported@vse.cz',
        idReportList: 1,
        idGroup: 999,
      };

      prisma.user.findUnique.mockResolvedValue({ email: 'reported@vse.cz' });
      prisma.reportList.findUnique.mockResolvedValue({ id: 1 });
      prisma.group.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Skupina s ID 999 neexistuje.');
    });

    it('měl by vrátit 400 když reporter není členem skupiny', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reported@vse.cz',
        idReportList: 1,
        idGroup: 1,
      };

      prisma.user.findUnique.mockResolvedValue({ email: 'reported@vse.cz' });
      prisma.reportList.findUnique.mockResolvedValue({ id: 1 });
      prisma.group.findUnique.mockResolvedValue({ id: 1 });
      prisma.request.findFirst.mockResolvedValue(null); // Reporter není v groupě

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Nejste členem této skupiny.');
    });

    it('měl by vrátit 400 když reported user není členem skupiny', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reported@vse.cz',
        idReportList: 1,
        idGroup: 1,
      };

      prisma.user.findUnique.mockResolvedValue({ email: 'reported@vse.cz' });
      prisma.reportList.findUnique.mockResolvedValue({ id: 1 });
      prisma.group.findUnique.mockResolvedValue({ id: 1 });

      prisma.request.findFirst
        .mockResolvedValueOnce({ emailUser: 'reporter@vse.cz', idGroup: 1 }) // reporter je v groupě
        .mockResolvedValueOnce(null); // reported není v groupě

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Nahlášený uživatel není členem této skupiny.');
    });

    it('měl by vrátit 400 když report už existuje', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reported@vse.cz',
        idReportList: 1,
        idGroup: 1,
      };

      prisma.user.findUnique.mockResolvedValue({ email: 'reported@vse.cz' });
      prisma.reportList.findUnique.mockResolvedValue({ id: 1 });
      prisma.group.findUnique.mockResolvedValue({ id: 1 });

      prisma.request.findFirst
        .mockResolvedValueOnce({ emailUser: 'reporter@vse.cz', idGroup: 1 })
        .mockResolvedValueOnce({ emailUser: 'reported@vse.cz', idGroup: 1 });

      prisma.report.findFirst.mockResolvedValue({ id: 1 }); // Existující report

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Tento uživatel už byl v této skupině nahlášen za tento důvod.');
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      const reportData = {
        reportedUser: 'reported@vse.cz',
        idReportList: 1,
        idGroup: 1,
      };

      prisma.user.findUnique.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .post('/api/report/create')
        .set('Authorization', `Bearer ${validToken}`)
        .send(reportData);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});

describe('reportController - getMyReports()', () => {
  let validToken;

  beforeAll(() => {
    validToken = jwt.sign(
      { email: 'reporter@vse.cz' },
      process.env.JWT_SECRET || 'test-secret',
      { expiresIn: '1h' }
    );
  });

  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit všechny reporty uživatele', async () => {
      // Arrange
      const mockReports = [
        {
          id: 1,
          reportedUser: 'user1@vse.cz',
          reporterUser: 'reporter@vse.cz',
          idReportList: 1,
          idGroup: 1,
          reportList: { id: 1, name: 'Nevhodné chování' },
          group: { id: 1 },
        },
        {
          id: 2,
          reportedUser: 'user2@vse.cz',
          reporterUser: 'reporter@vse.cz',
          idReportList: 2,
          idGroup: 1,
          reportList: { id: 2, name: 'Spam' },
          group: { id: 1 },
        },
      ];

      prisma.report.findMany.mockResolvedValue(mockReports);

      // Act
      const response = await request(app)
        .get('/api/report/my-reports')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.reports).toHaveLength(2);
      expect(response.body.count).toBe(2);
      expect(prisma.report.findMany).toHaveBeenCalledWith({
        where: { reporterUser: 'reporter@vse.cz' },
        include: { reportList: true, group: true },
        orderBy: { id: 'desc' },
      });
    });

    it('měl by vrátit prázdné pole když uživatel nemá reporty', async () => {
      // Arrange
      prisma.report.findMany.mockResolvedValue([]);

      // Act
      const response = await request(app)
        .get('/api/report/my-reports')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.reports).toEqual([]);
      expect(response.body.count).toBe(0);
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.report.findMany.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .get('/api/report/my-reports')
        .set('Authorization', `Bearer ${validToken}`);

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});

describe('reportController - getReportList()', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit seznam všech důvodů nahlášení', async () => {
      // Arrange
      const mockReportLists = [
        { id: 1, name: 'Nevhodné chování', weight: 10 },
        { id: 2, name: 'Spam', weight: 5 },
        { id: 3, name: 'Nepřišel na sraz', weight: 15 },
      ];

      prisma.reportList.findMany.mockResolvedValue(mockReportLists);

      // Act
      const response = await request(app).get('/api/report/list');

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual(mockReportLists);
      expect(prisma.reportList.findMany).toHaveBeenCalledWith({
        orderBy: { id: 'asc' },
      });
    });

    it('měl by vrátit prázdné pole když nejsou žádné důvody', async () => {
      // Arrange
      prisma.reportList.findMany.mockResolvedValue([]);

      // Act
      const response = await request(app).get('/api/report/list');

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual([]);
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.reportList.findMany.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app).get('/api/report/list');

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});

describe('reportController - getUserReportWeight()', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit celkovou váhu reportů uživatele', async () => {
      // Arrange
      const mockReports = [
        {
          id: 1,
          reportedUser: 'reported@vse.cz',
          idReportList: 1,
          reportList: { id: 1, name: 'Nevhodné chování', weight: 10 },
        },
        {
          id: 2,
          reportedUser: 'reported@vse.cz',
          idReportList: 1,
          reportList: { id: 1, name: 'Nevhodné chování', weight: 10 },
        },
        {
          id: 3,
          reportedUser: 'reported@vse.cz',
          idReportList: 2,
          reportList: { id: 2, name: 'Spam', weight: 5 },
        },
      ];

      prisma.user.findUnique.mockResolvedValue({ email: 'reported@vse.cz' });
      prisma.report.findMany.mockResolvedValue(mockReports);

      // Act
      const response = await request(app)
        .post('/api/report/user-weight')
        .send({ email: 'reported@vse.cz' });

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.email).toBe('reported@vse.cz');
      expect(response.body.totalWeight).toBe(25); // 10 + 10 + 5
      expect(response.body.totalReports).toBe(3);
      expect(response.body.weightByReason).toHaveLength(2);
      expect(response.body.weightByReason[0].weight).toBe(20); // 2x10
      expect(response.body.weightByReason[0].count).toBe(2);
      expect(response.body.weightByReason[1].weight).toBe(5);
      expect(response.body.weightByReason[1].count).toBe(1);
    });

    it('měl by vrátit nulu když uživatel nemá reporty', async () => {
      // Arrange
      prisma.user.findUnique.mockResolvedValue({ email: 'clean@vse.cz' });
      prisma.report.findMany.mockResolvedValue([]);

      // Act
      const response = await request(app)
        .post('/api/report/user-weight')
        .send({ email: 'clean@vse.cz' });

      // Assert
      expect(response.status).toBe(200);
      expect(response.body.totalWeight).toBe(0);
      expect(response.body.totalReports).toBe(0);
      expect(response.body.weightByReason).toEqual([]);
    });
  });

  describe('Validační chyby', () => {
    it('měl by vrátit 400 když email není poskytnut', async () => {
      // Act
      const response = await request(app)
        .post('/api/report/user-weight')
        .send({});

      // Assert
      expect(response.status).toBe(400);
      expect(response.body.error).toBe('Email uživatele je vyžadován.');
    });

    it('měl by vrátit 404 když uživatel neexistuje', async () => {
      // Arrange
      prisma.user.findUnique.mockResolvedValue(null);

      // Act
      const response = await request(app)
        .post('/api/report/user-weight')
        .send({ email: 'nonexistent@vse.cz' });

      // Assert
      expect(response.status).toBe(404);
      expect(response.body.error).toBe('Uživatel s emailem nonexistent@vse.cz neexistuje.');
    });
  });

  describe('Chyby serveru', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.user.findUnique.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app)
        .post('/api/report/user-weight')
        .send({ email: 'test@vse.cz' });

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});
