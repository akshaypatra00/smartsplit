BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "expenses" ADD COLUMN "status" text;
ALTER TABLE "expenses" ADD COLUMN "notificationsSent" boolean;

--
-- MIGRATION VERSION FOR splitsmart
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('splitsmart', '20261221101009950', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261221101009950', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();


COMMIT;
