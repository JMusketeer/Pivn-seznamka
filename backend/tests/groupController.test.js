import { jest, describe, it, expect, beforeEach } from '@jest/globals';
import request from 'supertest';
import express from 'express';

// Mock dependencies
jest.unstable_mockModule('../lib/prisma.js', () => ({
  prisma: {
    request: {
      findFirst: jest.fn(),
    },
    group: {
      findUnique: jest.fn(),
    },
  },
}));

jest.unstable_mockModule('../services/matchingService.js', () => ({
  runMatching: jest.fn(),
}));

jest.unstable_mockModule('../utils/dateUtils.js', () => ({
  getPragueToday: jest.fn(),
}));

const { getCurrentGroup, triggerMatching } = await import('../controllers/groupController.js');
const { prisma } = await import('../lib/prisma.js');
const { runMatching } = await import('../services/matchingService.js');
const { getPragueToday } = await import('../utils/dateUtils.js');

// Setup Express app
const app = express();
app.use(express.json());

// Mock auth middleware (zjednodušený pro test)
const mockAuth = (req, res, next) => {
  req.user = { email: 'test@vse.cz' };
  next();
};

// Routes
app.get('/api/group/current', mockAuth, getCurrentGroup);
app.post('/api/group/match', mockAuth, triggerMatching);

describe('Group Controller Endpoints', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    getPragueToday.mockReturnValue(new Date('2024-01-01T00:00:00.000Z'));
  });

  describe('GET /api/group/current', () => {
    it('should return 200 and group data if user is in a group', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue({ idGroup: 123 });
      prisma.group.findUnique.mockResolvedValue({
        id: 123,
        location: { name: 'Žižkov' },
        requests: [],
        pubs: []
      });

      // Act
      const res = await request(app).get('/api/group/current');

      // Assert
      expect(res.status).toBe(200);
      expect(res.body.id).toBe(123);
      expect(res.body.location.name).toBe('Žižkov');
    });

    it('should return 404 if user has no request for today', async () => {
      // Arrange
      prisma.request.findFirst.mockResolvedValue(null);

      // Act
      const res = await request(app).get('/api/group/current');

      // Assert
      expect(res.status).toBe(404);
      expect(res.body.message).toContain('nejste v žádné skupině');
    });
  });

  describe('POST /api/group/match', () => {
    it('should trigger matching service and return 200', async () => {
      // Arrange
      runMatching.mockResolvedValue();

      // Act
      const res = await request(app).post('/api/group/match');

      // Assert
      expect(res.status).toBe(200);
      expect(res.body.message).toBe('Párování dokončeno.');
      expect(runMatching).toHaveBeenCalled();
    });
  });
});