import { jest, describe, it, expect, beforeEach } from '@jest/globals';

// Mock Prisma
jest.unstable_mockModule('../lib/prisma.js', () => ({
  prisma: {
    request: {
      findMany: jest.fn(),
      updateMany: jest.fn(),
    },
    group: {
      create: jest.fn(),
    },
  },
}));

// Mock dateUtils
jest.unstable_mockModule('../utils/dateUtils.js', () => ({
  getPragueToday: jest.fn(),
}));

const { runMatching } = await import('../services/matchingService.js');
const { prisma } = await import('../lib/prisma.js');
const { getPragueToday } = await import('../utils/dateUtils.js');

describe('Matching Service Algorithm', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    // Fixujeme datum pro testy
    getPragueToday.mockReturnValue(new Date('2024-01-01T00:00:00.000Z'));
  });

  it('should group users by location', async () => {
    // Arrange
    const mockRequests = [
      { id: 1, idLocation: 1, sameGender: false, numOfPeople: 1, numOfBeers: 1, user: { idGender: 1 } },
      { id: 2, idLocation: 1, sameGender: false, numOfPeople: 1, numOfBeers: 1, user: { idGender: 1 } },
      { id: 3, idLocation: 2, sameGender: false, numOfPeople: 1, numOfBeers: 1, user: { idGender: 1 } },
      { id: 4, idLocation: 2, sameGender: false, numOfPeople: 1, numOfBeers: 1, user: { idGender: 1 } },
    ];

    prisma.request.findMany.mockResolvedValue(mockRequests);
    
    // Mock group creation to return unique IDs
    let groupId = 1;
    prisma.group.create.mockImplementation(() => Promise.resolve({ id: groupId++ }));

    // Act
    await runMatching();

    // Assert
    // Měly by vzniknout 2 skupiny (jedna pro lokaci 1, jedna pro lokaci 2)
    expect(prisma.group.create).toHaveBeenCalledTimes(2);
    
    // Ověříme, že se volalo create s správnými lokacemi
    const calls = prisma.group.create.mock.calls;
    const locations = calls.map(c => c[0].data.idLocation).sort();
    expect(locations).toEqual([1, 2]);

    // Ověříme update requestů
    expect(prisma.request.updateMany).toHaveBeenCalledTimes(2);
  });

  it('should respect strict gender preference', async () => {
    // Arrange
    // 3 muži (strict), 3 ženy (strict) v jedné lokaci
    const mockRequests = [
      { id: 1, idLocation: 1, sameGender: true, numOfPeople: 1, user: { idGender: 1 } },
      { id: 2, idLocation: 1, sameGender: true, numOfPeople: 1, user: { idGender: 1 } },
      { id: 3, idLocation: 1, sameGender: true, numOfPeople: 1, user: { idGender: 1 } },
      { id: 4, idLocation: 1, sameGender: true, numOfPeople: 1, user: { idGender: 2 } },
      { id: 5, idLocation: 1, sameGender: true, numOfPeople: 1, user: { idGender: 2 } },
      { id: 6, idLocation: 1, sameGender: true, numOfPeople: 1, user: { idGender: 2 } },
    ];

    prisma.request.findMany.mockResolvedValue(mockRequests);
    prisma.group.create.mockResolvedValue({ id: 1 });

    // Act
    await runMatching();

    // Assert
    // Měly by vzniknout 2 skupiny (jedna pro muže, jedna pro ženy)
    expect(prisma.group.create).toHaveBeenCalledTimes(2);
  });

  it('should prioritize language and group size', async () => {
    // Arrange
    // 7 lidí, stejná lokace, žádný strict gender.
    // První 3 chtějí malou skupinu (numOfPeople=1 -> target 3) a jazyk 1.
    // Další 4 chtějí jazyk 2.

    const mockRequests = [
      { id: 1, idLocation: 1, sameGender: false, numOfPeople: 1, idPreferredLanguage: 1, numOfBeers: 3, user: { idGender: 1 } }, // Target size 3
      { id: 2, idLocation: 1, sameGender: false, numOfPeople: 1, idPreferredLanguage: 1, numOfBeers: 3, user: { idGender: 1 } },
      { id: 3, idLocation: 1, sameGender: false, numOfPeople: 1, idPreferredLanguage: 1, numOfBeers: 3, user: { idGender: 1 } },
      // Tihle 3 by měli tvořit skupinu (protože leader chce 3)

      { id: 4, idLocation: 1, sameGender: false, numOfPeople: 2, idPreferredLanguage: 2, numOfBeers: 1, user: { idGender: 1 } }, // Target 4
      { id: 5, idLocation: 1, sameGender: false, numOfPeople: 2, idPreferredLanguage: 2, numOfBeers: 1, user: { idGender: 1 } },
      { id: 6, idLocation: 1, sameGender: false, numOfPeople: 2, idPreferredLanguage: 2, numOfBeers: 1, user: { idGender: 1 } },
      { id: 7, idLocation: 1, sameGender: false, numOfPeople: 2, idPreferredLanguage: 2, numOfBeers: 1, user: { idGender: 1 } },
    ];

    prisma.request.findMany.mockResolvedValue(mockRequests);

    // Mock group creation to return unique IDs
    let groupId = 1;
    prisma.group.create.mockImplementation(() => Promise.resolve({ id: groupId++ }));

    // Act
    await runMatching();

    // Assert
    // Měly by vzniknout 2 skupiny. První 3 lidi (jazyk 1) a druhá 4 (jazyk 2).
    expect(prisma.group.create).toHaveBeenCalledTimes(2);
  });
});