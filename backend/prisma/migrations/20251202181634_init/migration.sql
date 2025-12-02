-- CreateTable
CREATE TABLE "user" (
    "email" VARCHAR(100) NOT NULL,
    "name" VARCHAR(100),
    "surname" VARCHAR(100),
    "faculty" INTEGER,
    "field" TEXT,
    "semester" INTEGER,
    "fav_beer" TEXT,
    "id_gender" INTEGER,
    "verified" BOOLEAN,

    CONSTRAINT "user_pkey" PRIMARY KEY ("email")
);

-- CreateTable
CREATE TABLE "gender" (
    "id" INTEGER NOT NULL,
    "type" TEXT,

    CONSTRAINT "gender_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "location" (
    "id" INTEGER NOT NULL,
    "name" TEXT,

    CONSTRAINT "location_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "group" (
    "id" INTEGER NOT NULL,
    "lock" BOOLEAN,
    "id_location" INTEGER,

    CONSTRAINT "group_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pub" (
    "id" INTEGER NOT NULL,
    "name" TEXT,
    "id_group" INTEGER,
    "votes" INTEGER,

    CONSTRAINT "pub_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "request" (
    "id" INTEGER NOT NULL,
    "num_of_people" INTEGER,
    "num_of_beers" INTEGER,
    "id_location" INTEGER,
    "same_gender" BOOLEAN,
    "email_user" VARCHAR(100),
    "date" DATE,
    "id_group" INTEGER,

    CONSTRAINT "request_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_list" (
    "id" INTEGER NOT NULL,
    "name" TEXT,
    "weight" DOUBLE PRECISION,

    CONSTRAINT "report_list_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report" (
    "id" SERIAL NOT NULL,
    "id_report_list" INTEGER,
    "reported_user" TEXT,
    "reporter_user" TEXT,

    CONSTRAINT "report_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "login_code" (
    "id" SERIAL NOT NULL,
    "email" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "login_code_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "login_code_email_key" ON "login_code"("email");

-- AddForeignKey
ALTER TABLE "user" ADD CONSTRAINT "user_id_gender_fkey" FOREIGN KEY ("id_gender") REFERENCES "gender"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "group" ADD CONSTRAINT "group_id_location_fkey" FOREIGN KEY ("id_location") REFERENCES "location"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pub" ADD CONSTRAINT "pub_id_group_fkey" FOREIGN KEY ("id_group") REFERENCES "group"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "request" ADD CONSTRAINT "request_id_location_fkey" FOREIGN KEY ("id_location") REFERENCES "location"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "request" ADD CONSTRAINT "request_email_user_fkey" FOREIGN KEY ("email_user") REFERENCES "user"("email") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "request" ADD CONSTRAINT "request_id_group_fkey" FOREIGN KEY ("id_group") REFERENCES "group"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report" ADD CONSTRAINT "report_id_report_list_fkey" FOREIGN KEY ("id_report_list") REFERENCES "report_list"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report" ADD CONSTRAINT "report_reported_user_fkey" FOREIGN KEY ("reported_user") REFERENCES "user"("email") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report" ADD CONSTRAINT "report_reporter_user_fkey" FOREIGN KEY ("reporter_user") REFERENCES "user"("email") ON DELETE CASCADE ON UPDATE CASCADE;
