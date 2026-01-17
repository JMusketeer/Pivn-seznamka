-- CreateTable
CREATE TABLE "pub_vote" (
    "id" SERIAL NOT NULL,
    "id_pub" INTEGER NOT NULL,
    "id_group" INTEGER NOT NULL,
    "voter_user" VARCHAR(100) NOT NULL,

    CONSTRAINT "pub_vote_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "pub_vote_voter_user_id_group_key" ON "pub_vote"("voter_user", "id_group");

-- AddForeignKey
ALTER TABLE "pub_vote" ADD CONSTRAINT "pub_vote_id_pub_fkey" FOREIGN KEY ("id_pub") REFERENCES "pub"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pub_vote" ADD CONSTRAINT "pub_vote_id_group_fkey" FOREIGN KEY ("id_group") REFERENCES "group"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pub_vote" ADD CONSTRAINT "pub_vote_voter_user_fkey" FOREIGN KEY ("voter_user") REFERENCES "user"("email") ON DELETE CASCADE ON UPDATE CASCADE;
