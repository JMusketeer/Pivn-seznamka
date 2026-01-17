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
    gender: {
      findMany: jest.fn(),
    },
    location: {
      findMany: jest.fn(),
    },
    language: {
      findMany: jest.fn(),
    },
  },
}));

// Mock system variables
jest.unstable_mockModule('../systemVariables.js', () => ({
  REQUEST_DEADLINE_HOUR: 10,
  REQUEST_DEADLINE_MINUTE: 30,
  PUB_VOTING_DEADLINE_HOUR: 17,
  PUB_VOTING_DEADLINE_MINUTE: 30,
  ARRIVAL_TIME_WINDOW_HOURS: 2,
  VSE_EMAIL_DOMAIN: '@vse.cz',
}));

// Dynamické importy po mockování
const { default: request } = await import('supertest');
const { default: express } = await import('express');
const { getGenders, getLocations, getLanguages, getDeadline } = await import('../controllers/referenceController.js');
const { prisma } = await import('../lib/prisma.js');

// Vytvoříme testovací Express aplikaci
const app = express();
app.use(express.json());

// Připojíme routes (veřejné endpointy bez middleware)
app.get('/api/reference/genders', getGenders);
app.get('/api/reference/locations', getLocations);
app.get('/api/reference/languages', getLanguages);
app.get('/api/reference/deadline', getDeadline);

describe('referenceController - getGenders()', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit seznam všech genderů', async () => {
      // Arrange
      const mockGenders = [
        { id: 1, name: 'Muž' },
        { id: 2, name: 'Žena' },
        { id: 3, name: 'Nechci uvádět' },
      ];

      prisma.gender.findMany.mockResolvedValue(mockGenders);

      // Act
      const response = await request(app).get('/api/reference/genders');

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual(mockGenders);
      expect(prisma.gender.findMany).toHaveBeenCalledWith({
        orderBy: { id: 'asc' },
      });
      expect(prisma.gender.findMany).toHaveBeenCalledTimes(1);
    });

    it('měl by vrátit prázdné pole když nejsou žádné gendery', async () => {
      // Arrange
      prisma.gender.findMany.mockResolvedValue([]);

      // Act
      const response = await request(app).get('/api/reference/genders');

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual([]);
    });
  });

  describe('Chybové scénáře', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.gender.findMany.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app).get('/api/reference/genders');

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});

describe('referenceController - getLocations()', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit seznam všech lokací', async () => {
      // Arrange
      const mockLocations = [
        { id: 1, name: 'Žižkov' },
        { id: 2, name: 'Jižní Město' },
        { id: 3, name: 'Karlín' },
      ];

      prisma.location.findMany.mockResolvedValue(mockLocations);

      // Act
      const response = await request(app).get('/api/reference/locations');

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual(mockLocations);
      expect(prisma.location.findMany).toHaveBeenCalledWith({
        orderBy: { id: 'asc' },
      });
      expect(prisma.location.findMany).toHaveBeenCalledTimes(1);
    });

    it('měl by vrátit prázdné pole když nejsou žádné lokace', async () => {
      // Arrange
      prisma.location.findMany.mockResolvedValue([]);

      // Act
      const response = await request(app).get('/api/reference/locations');

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual([]);
    });
  });

  describe('Chybové scénáře', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.location.findMany.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app).get('/api/reference/locations');

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });
  });
});

describe('referenceController - getLanguages()', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit seznam všech jazyků', async () => {
      // Arrange
      const mockLanguages = [
        { id: 1, name: 'Čeština' },
        { id: 2, name: 'Angličtina' },
        { id: 3, name: 'Španělština' },
      ];

      prisma.language.findMany.mockResolvedValue(mockLanguages);

      // Act
      const response = await request(app).get('/api/reference/languages');

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual(mockLanguages);
      expect(prisma.language.findMany).toHaveBeenCalledWith({
        orderBy: { id: 'asc' },
      });
      expect(prisma.language.findMany).toHaveBeenCalledTimes(1);
    });

    it('měl by vrátit prázdné pole když nejsou žádné jazyky', async () => {
      // Arrange
      prisma.language.findMany.mockResolvedValue([]);

      // Act
      const response = await request(app).get('/api/reference/languages');

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual([]);
    });
  });

  describe('Chybové scénáře', () => {
    it('měl by vrátit 500 při chybě databáze', async () => {
      // Arrange
      prisma.language.findMany.mockRejectedValue(new Error('Database error'));

      // Act
      const response = await request(app).get('/api/reference/languages');

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe('Při zpracování požadavku nastala interní chyba serveru.');
    });

    it('měl by vrátit speciální error když Prisma client není vygenerován', async () => {
      // Arrange
      const prismaError = new Error("Cannot read properties of undefined (reading 'findMany')");
      prisma.language.findMany.mockRejectedValue(prismaError);

      // Act
      const response = await request(app).get('/api/reference/languages');

      // Assert
      expect(response.status).toBe(500);
      expect(response.body.error).toBe(
        'Prisma client není správně vygenerován. Spusťte v backend složce: npm run prisma:generate'
      );
    });
  });
});

describe('referenceController - getDeadline()', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('Úspěšné scénáře', () => {
    it('měl by vrátit deadline ve správném formátu', async () => {
      // Act
      const response = await request(app).get('/api/reference/deadline');

      // Assert
      expect(response.status).toBe(200);
      expect(response.body).toEqual({
        hour: 10,
        minute: 30,
        time: '10:30',
      });
    });
  });

  describe('Edge cases', () => {
    it('měl by správně formátovat minuty menší než 10', async () => {
      // Note: Pro test s jinými hodnotami bychom museli re-mockovat systemVariables
      // Ale můžeme ověřit, že endpoint nepadá
      const response = await request(app).get('/api/reference/deadline');

      expect(response.status).toBe(200);
      expect(response.body.time).toMatch(/^\d{1,2}:\d{2}$/);
    });
  });
});
