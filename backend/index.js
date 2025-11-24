import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('Backend server starting...');
  
  // Test database connection
  try {
    await prisma.$connect();
    console.log('Database connected successfully!');
    
    //uncomment when database is set up
    // const users = await prisma.user.findMany();
    // console.log('Users:', users);
    
  } catch (error) {
    console.error('Database connection failed:', error.message);
    console.log('Make sure PostgreSQL is running and DATABASE_URL is correct in .env file');
  }
}

main()
  .catch((e) => {
    console.error('Error:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });

