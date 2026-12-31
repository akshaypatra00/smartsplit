BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "email_otps" (
    "id" bigserial PRIMARY KEY,
    "email" text NOT NULL,
    "code" text NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "email_otp_unique_idx" ON "email_otps" USING btree ("email");


--
-- MIGRATION VERSION FOR splitsmart
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('splitsmart', '20261221042914100', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261221042914100', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();


COMMIT;
