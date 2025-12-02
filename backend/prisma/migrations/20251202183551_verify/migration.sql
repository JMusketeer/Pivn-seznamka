/*
  Warnings:

  - The primary key for the `login_code` table will be changed. If it partially fails, the table could be left without primary key constraint.
  - You are about to alter the column `email` on the `login_code` table. The data in that column could be lost. The data in that column will be cast from `Text` to `VarChar(100)`.

*/
-- DropIndex
DROP INDEX "login_code_email_key";

-- AlterTable
ALTER TABLE "login_code" DROP CONSTRAINT "login_code_pkey",
ADD COLUMN     "used" BOOLEAN NOT NULL DEFAULT false,
ALTER COLUMN "id" DROP DEFAULT,
ALTER COLUMN "id" SET DATA TYPE TEXT,
ALTER COLUMN "email" SET DATA TYPE VARCHAR(100),
ADD CONSTRAINT "login_code_pkey" PRIMARY KEY ("id");
DROP SEQUENCE "login_code_id_seq";

-- CreateIndex
CREATE INDEX "login_code_email_used_idx" ON "login_code"("email", "used");

-- AddForeignKey
ALTER TABLE "login_code" ADD CONSTRAINT "login_code_email_fkey" FOREIGN KEY ("email") REFERENCES "user"("email") ON DELETE CASCADE ON UPDATE CASCADE;
