/*
  Warnings:

  - You are about to drop the column `preferred_language` on the `request` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "request" DROP COLUMN "preferred_language",
ADD COLUMN     "id_preferred_language" SMALLINT;

-- CreateTable
CREATE TABLE "language" (
    "id" SMALLINT NOT NULL,
    "name" TEXT,

    CONSTRAINT "language_pkey" PRIMARY KEY ("id")
);

-- AddForeignKey
ALTER TABLE "request" ADD CONSTRAINT "request_id_preferred_language_fkey" FOREIGN KEY ("id_preferred_language") REFERENCES "language"("id") ON DELETE SET NULL ON UPDATE CASCADE;
