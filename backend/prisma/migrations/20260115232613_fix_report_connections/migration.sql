-- DropForeignKey
ALTER TABLE "report" DROP CONSTRAINT "report_reported_user_fkey";

-- DropForeignKey
ALTER TABLE "report" DROP CONSTRAINT "report_reporter_user_fkey";

-- AlterTable
ALTER TABLE "report" ADD COLUMN     "id_group" INTEGER;

-- AddForeignKey
ALTER TABLE "report" ADD CONSTRAINT "report_id_group_fkey" FOREIGN KEY ("id_group") REFERENCES "group"("id") ON DELETE SET NULL ON UPDATE CASCADE;
