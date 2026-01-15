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
  await prisma.gender.upsert({
    where: { id: 3 },
    update: {},
    create: { id: 3, type: 'Jiné' },
  });
  await prisma.gender.upsert({
    where: { id: 4 },
    update: {},
    create: { id: 4, type: 'Nechci uvádět' },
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

  // 2.1. Vytvoření jazyků (Languages)
  await prisma.language.upsert({
    where: { id: 1 },
    update: {},
    create: { id: 1, name: 'Čeština' },
  });
  await prisma.language.upsert({
    where: { id: 2 },
    update: {},
    create: { id: 2, name: 'Angličtina' },
  });
  console.log('Languages seeded.');

  // 3. Vytvoření report listu (ReportList)
  await prisma.reportList.upsert({
    where: { id: 1 },
    update: {},
    create: { id: 1, name: 'Smrdí', weight: 50 },
  });
  await prisma.reportList.upsert({
    where: { id: 2 },
    update: {},
    create: { id: 2, name: 'Nepřišel', weight: 80 },
  });
  await prisma.reportList.upsert({
    where: { id: 3 },
    update: {},
    create: { id: 3, name: 'Nevhodné chování', weight: 100 },
  });
  console.log('ReportList seeded.');

  // 4. Vytvoření testovacího uživatele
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