/*
  Warnings:

  - The primary key for the `gender` table will be changed. If it partially fails, the table could be left without primary key constraint.
  - You are about to alter the column `id` on the `gender` table. The data in that column could be lost. The data in that column will be cast from `Integer` to `SmallInt`.
  - You are about to alter the column `votes` on the `pub` table. The data in that column could be lost. The data in that column will be cast from `Integer` to `SmallInt`.
  - You are about to alter the column `id_report_list` on the `report` table. The data in that column could be lost. The data in that column will be cast from `Integer` to `SmallInt`.
  - You are about to alter the column `reported_user` on the `report` table. The data in that column could be lost. The data in that column will be cast from `Text` to `VarChar(100)`.
  - You are about to alter the column `reporter_user` on the `report` table. The data in that column could be lost. The data in that column will be cast from `Text` to `VarChar(100)`.
  - The primary key for the `report_list` table will be changed. If it partially fails, the table could be left without primary key constraint.
  - You are about to alter the column `id` on the `report_list` table. The data in that column could be lost. The data in that column will be cast from `Integer` to `SmallInt`.
  - You are about to alter the column `weight` on the `report_list` table. The data in that column could be lost. The data in that column will be cast from `DoublePrecision` to `Real`.
  - You are about to alter the column `num_of_people` on the `request` table. The data in that column could be lost. The data in that column will be cast from `Integer` to `SmallInt`.
  - You are about to alter the column `num_of_beers` on the `request` table. The data in that column could be lost. The data in that column will be cast from `Integer` to `SmallInt`.
  - You are about to alter the column `faculty` on the `user` table. The data in that column could be lost. The data in that column will be cast from `Integer` to `SmallInt`.
  - You are about to alter the column `semester` on the `user` table. The data in that column could be lost. The data in that column will be cast from `Integer` to `SmallInt`.
  - You are about to alter the column `id_gender` on the `user` table. The data in that column could be lost. The data in that column will be cast from `Integer` to `SmallInt`.

*/
-- DropForeignKey
ALTER TABLE "report" DROP CONSTRAINT "report_id_report_list_fkey";

-- DropForeignKey
ALTER TABLE "report" DROP CONSTRAINT "report_reported_user_fkey";

-- DropForeignKey
ALTER TABLE "report" DROP CONSTRAINT "report_reporter_user_fkey";

-- DropForeignKey
ALTER TABLE "user" DROP CONSTRAINT "user_id_gender_fkey";

-- AlterTable
ALTER TABLE "gender" DROP CONSTRAINT "gender_pkey",
ALTER COLUMN "id" SET DATA TYPE SMALLINT,
ADD CONSTRAINT "gender_pkey" PRIMARY KEY ("id");

-- AlterTable
CREATE SEQUENCE group_id_seq;
ALTER TABLE "group" ALTER COLUMN "id" SET DEFAULT nextval('group_id_seq');
ALTER SEQUENCE group_id_seq OWNED BY "group"."id";

-- AlterTable
CREATE SEQUENCE pub_id_seq;
ALTER TABLE "pub" ALTER COLUMN "id" SET DEFAULT nextval('pub_id_seq'),
ALTER COLUMN "votes" SET DATA TYPE SMALLINT;
ALTER SEQUENCE pub_id_seq OWNED BY "pub"."id";

-- AlterTable
ALTER TABLE "report" ALTER COLUMN "id_report_list" SET DATA TYPE SMALLINT,
ALTER COLUMN "reported_user" SET DATA TYPE VARCHAR(100),
ALTER COLUMN "reporter_user" SET DATA TYPE VARCHAR(100);

-- AlterTable
ALTER TABLE "report_list" DROP CONSTRAINT "report_list_pkey",
ALTER COLUMN "id" SET DATA TYPE SMALLINT,
ALTER COLUMN "weight" SET DATA TYPE REAL,
ADD CONSTRAINT "report_list_pkey" PRIMARY KEY ("id");

-- AlterTable
CREATE SEQUENCE request_id_seq;
ALTER TABLE "request" ALTER COLUMN "id" SET DEFAULT nextval('request_id_seq'),
ALTER COLUMN "num_of_people" SET DATA TYPE SMALLINT,
ALTER COLUMN "num_of_beers" SET DATA TYPE SMALLINT;
ALTER SEQUENCE request_id_seq OWNED BY "request"."id";

-- AlterTable
ALTER TABLE "user" ALTER COLUMN "faculty" SET DATA TYPE SMALLINT,
ALTER COLUMN "semester" SET DATA TYPE SMALLINT,
ALTER COLUMN "id_gender" SET DATA TYPE SMALLINT;

-- AddForeignKey
ALTER TABLE "user" ADD CONSTRAINT "user_id_gender_fkey" FOREIGN KEY ("id_gender") REFERENCES "gender"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report" ADD CONSTRAINT "report_id_report_list_fkey" FOREIGN KEY ("id_report_list") REFERENCES "report_list"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report" ADD CONSTRAINT "report_reported_user_fkey" FOREIGN KEY ("reported_user") REFERENCES "user"("email") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report" ADD CONSTRAINT "report_reporter_user_fkey" FOREIGN KEY ("reporter_user") REFERENCES "user"("email") ON DELETE CASCADE ON UPDATE CASCADE;
