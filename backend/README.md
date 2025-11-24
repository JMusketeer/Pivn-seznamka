# Backend - Beer List Application

## Setup

### Prerequisites
- Node.js and npm installed
- PostgreSQL installed and running

### Installation

1. Install dependencies:
```bash
npm install
```

2. Generate Prisma Client:
```bash
npm run prisma:generate
```

3. Set up environment variables:
   - Copy `.env.example` to `.env`
   - Update `DATABASE_URL` with your PostgreSQL credentials

### Database Setup

We use **two separate databases on the same PostgreSQL server**:
- **Development**: `piwko_dev`
- **Production**: `piwko_prod`

#### Creating the databases:

```sql
-- Connect to PostgreSQL
psql -U postgres

-- Create development database
CREATE DATABASE piwko_dev;

-- Create production database
CREATE DATABASE piwko_prod;

-- Exit psql
\q
```

#### Setting up the schema:

**For development (local or remote database):**
```bash
# Make sure .env points to piwko_dev
# Local: DATABASE_URL="postgresql://postgres:password@localhost:5432/piwko_dev"
# Remote: DATABASE_URL="postgresql://postgres:password@your-server-ip:5432/piwko_dev"

# Run migrations or push schema
npm run prisma:migrate:dev
# OR
npm run prisma:push
```

**For production:**
```bash
# Update .env to point to piwko_prod (or set environment variable)
# Local: DATABASE_URL="postgresql://postgres:password@localhost:5432/piwko_prod"
# Remote: DATABASE_URL="postgresql://postgres:password@your-server-ip:5432/piwko_prod"

# Run migrations
npm run prisma:migrate:prod
```

**Note:** All Prisma commands work the same whether your database is local or remote. Just update the `DATABASE_URL` in your `.env` file.

### Environment Variables

Create a `.env` file in the `backend` folder:

**For local database (PostgreSQL on your Windows machine):**
```env
# Development database
DATABASE_URL="postgresql://postgres:password@localhost:5432/piwko_dev"

# Production database
# DATABASE_URL="postgresql://postgres:password@localhost:5432/piwko_prod"
```

**For remote database (PostgreSQL on Linux server):**
```env
# Development database on remote server
DATABASE_URL="postgresql://postgres:password@your-server-ip:5432/piwko_dev"

# Production database on remote server
# DATABASE_URL="postgresql://postgres:password@your-server-ip:5432/piwko_prod"
```

**Important:** 
- Replace `your-server-ip` with your actual server IP address or domain name
- Never commit `.env` file to git - it contains sensitive credentials
- All scripts work the same whether database is local or remote - just change the connection string

### Available Scripts

#### Server Scripts

**`npm run dev`**
- **Purpose**: Run the backend server in development mode
- **Where**: Local development (Windows machine)
- **What it does**: Starts the Node.js server from `index.js`
- **Use when**: Developing and testing locally

**`npm run dev:prod`**
- **Purpose**: Run the backend server in production mode
- **Where**: Production server (Linux)
- **What it does**: Starts the server with `NODE_ENV=production`
- **Use when**: Running on production server
- **Note**: Uses Unix syntax (works on Linux, not Windows)

#### Prisma Scripts

**`npm run prisma:generate`**
- **Purpose**: Generate Prisma Client from your schema
- **When to use**: After changing `prisma/schema.prisma` or after `npm install`
- **What it does**: Creates type-safe database client in `node_modules/.prisma/client/`
- **Required**: Must run this before using Prisma in your code

**`npm run prisma:migrate:dev`**
- **Purpose**: Create and apply database migrations (development)
- **When to use**: When you change your Prisma schema and want to update the database
- **What it does**: Creates migration files and applies them to your database
- **Use for**: Development workflow with migration history

**`npm run prisma:migrate:prod`**
- **Purpose**: Deploy migrations in production (non-interactive)
- **Where**: Production server
- **When to use**: Deploying schema changes to production database
- **What it does**: Applies existing migrations without prompts
- **Use for**: Production deployments

**`npm run prisma:studio:dev`**
- **Purpose**: Open Prisma Studio - web-based database GUI (development)
- **What it does**: Opens browser at `http://localhost:5555` to view/edit database
- **Use when**: You want to visually browse, add, edit, or delete database records in dev database
- **Note**: Can run independently of your backend server

**`npm run prisma:studio:prod`**
- **Purpose**: Open Prisma Studio for production database
- **When to use**: View/edit production database (use with caution!)
- **What it does**: Same as `prisma:studio:dev` but for production database

**`npm run prisma:push`**
- **Purpose**: Push schema directly to database (bypasses migrations)
- **When to use**: Quick prototyping, testing schema changes
- **What it does**: Directly syncs your Prisma schema to database
- **Use for**: Development only - doesn't create migration history
- **Warning**: Not recommended for production - use migrations instead

### Database Structure

The database schema is defined in `prisma/schema.prisma`. Main models:
- **User** - User accounts
- **Request** - Beer meetup requests
- **Pub** - Pub/bar locations
- **Location** - Geographic locations
- **Group** - User groups
- **Gender** - Gender options
- **Report** - User reports
- **ReportList** - Report categories

### Switching Between Databases

To switch between dev and prod databases, simply update the `DATABASE_URL` in your `.env` file:

**Development:**
```env
DATABASE_URL="postgresql://postgres:password@localhost:5432/piwko_dev"
```

**Production:**
```env
DATABASE_URL="postgresql://postgres:password@localhost:5432/piwko_prod"
```

Or set the `DATABASE_URL` environment variable directly (recommended for production deployments).
