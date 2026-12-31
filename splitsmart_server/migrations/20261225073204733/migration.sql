BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_users" ADD COLUMN "lastSeenAt" timestamp without time zone;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "chat_messages" (
    "id" bigserial PRIMARY KEY,
    "groupId" bigint NOT NULL,
    "senderUserId" bigint NOT NULL,
    "senderName" text NOT NULL,
    "text" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "chat_group_created_idx" ON "chat_messages" USING btree ("groupId", "createdAt");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "chat_messages"
    ADD CONSTRAINT "chat_messages_fk_0"
    FOREIGN KEY("groupId")
    REFERENCES "groups"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR splitsmart
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('splitsmart', '20261225073204733', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225073204733', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();


COMMIT;
