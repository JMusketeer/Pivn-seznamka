import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('Start seeding...');

  // 1. Vytvoření pohlaví (Genders)
  // Používáme `upsert` pro případ, že by data již existovala.
  // `update: {}` znamená, že pokud záznam najde, nic s ním neudělá.
  await prisma.gender.upsert({
    where: { id: 1 },
    update: {},
    create: { id: 1, type: 'Muž' },
  });
  await prisma.gender.upsert({
    where: { id: 2 },
    update: {},
    create: { id: 2, type: 'Žena' },
  });
  console.log('Genders seeded.');

  // 2. Vytvoření lokací (Locations)
  await prisma.location.upsert({
    where: { id: 1 },
    update: {},
    create: { id: 1, name: 'Žižkov' },
  });
  await prisma.location.upsert({
    where: { id: 2 },
    update: {},
    create: { id: 2, name: 'Jižní Město' },
  });
  console.log('Locations seeded.');

  // 3. Vytvoření testovacího uživatele
  await prisma.user.upsert({
    where: { email: 'test@example.com' },
    update: {},
    create: {
      email: 'test@example.com',
      name: 'Franta',
      surname: 'Vomáčka',
      faculty: 4,
      field: 'AI',
      semester: 3,
      favBeer: "Plzeň",
      idGender: 1, // Muž
    },
  });
  console.log('Test user seeded.');

  console.log('Seeding finished.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });