


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "pg_graphql" WITH SCHEMA "graphql";






CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";






CREATE TYPE "public"."car_availability" AS ENUM (
    'available',
    'rented',
    'reserved',
    'maintenance'
);


ALTER TYPE "public"."car_availability" OWNER TO "postgres";


CREATE TYPE "public"."car_body_type" AS ENUM (
    'sedan',
    'SUV',
    'hatchback',
    'coupe',
    'convertible',
    'truck',
    'van',
    'minivan',
    'crossover',
    'pickup',
    'wagon',
    'jeep',
    'sport',
    'microcar',
    'electric',
    'other'
);


ALTER TYPE "public"."car_body_type" OWNER TO "postgres";


CREATE TYPE "public"."car_category" AS ENUM (
    'daily commute',
    'family',
    'business',
    'adventure / off-road',
    'vacation',
    'luxury / vip',
    'event',
    'airport transfer'
);


ALTER TYPE "public"."car_category" OWNER TO "postgres";


CREATE TYPE "public"."rental_status" AS ENUM (
    'reserved',
    'rented',
    'cancelled',
    'completed',
    'overdue',
    'pending_approval'
);


ALTER TYPE "public"."rental_status" OWNER TO "postgres";


CREATE TYPE "public"."user_role" AS ENUM (
    'customer',
    'agency'
);


ALTER TYPE "public"."user_role" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_agency_review_stats"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE
    agency_uuid uuid;
BEGIN
    -- Determine which agency the car belongs to
    IF (TG_OP = 'DELETE') THEN
        SELECT agency_id INTO agency_uuid FROM cars WHERE id = OLD.car_id;
    ELSE
        SELECT agency_id INTO agency_uuid FROM cars WHERE id = NEW.car_id;
    END IF;

    -- Update agency stats
    UPDATE agencies
    SET
        reviews_count = (
            SELECT COUNT(*)
            FROM reviews r
            JOIN cars c ON r.car_id = c.id
            WHERE c.agency_id = agency_uuid
        ),
        average_rating = (
            SELECT COALESCE(AVG(r.rating), 0)
            FROM reviews r
            JOIN cars c ON r.car_id = c.id
            WHERE c.agency_id = agency_uuid
        )
    WHERE id = agency_uuid;

    RETURN NULL;
END;
$$;


ALTER FUNCTION "public"."update_agency_review_stats"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_car_review_stats"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
    UPDATE cars
    SET
        average_rating = COALESCE((
            SELECT AVG(rating)::REAL
            FROM reviews
            WHERE car_id = COALESCE(NEW.car_id, OLD.car_id)
        ), 0),
        reviews_count = (
            SELECT COUNT(*)
            FROM reviews
            WHERE car_id = COALESCE(NEW.car_id, OLD.car_id)
        )
    WHERE id = COALESCE(NEW.car_id, OLD.car_id);

    RETURN NULL;
END;
$$;


ALTER FUNCTION "public"."update_car_review_stats"() OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."agencies" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "name" character varying(255) NOT NULL,
    "address" character varying(255),
    "phone" character varying(50),
    "email" character varying(255),
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "average_rating" real DEFAULT 0,
    "reviews_count" integer DEFAULT 0
);


ALTER TABLE "public"."agencies" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."car_images" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "car_id" "uuid" NOT NULL,
    "image_url" character varying(255) NOT NULL,
    "is_main" boolean DEFAULT false,
    "position" integer DEFAULT 0,
    "created_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."car_images" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."cars" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "agency_id" "uuid" NOT NULL,
    "category" "public"."car_category" NOT NULL,
    "body_type" "public"."car_body_type" NOT NULL,
    "brand" character varying(100) NOT NULL,
    "model" character varying(100) NOT NULL,
    "year" integer,
    "transmission" character varying(20),
    "fuel_type" character varying(20),
    "seats" integer,
    "doors" integer,
    "color" character varying(50),
    "license_plate" character varying(50) NOT NULL,
    "pricing" "jsonb" NOT NULL,
    "availability_status" "public"."car_availability" DEFAULT 'available'::"public"."car_availability",
    "description" "text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "average_rating" real DEFAULT 0,
    "reviews_count" integer DEFAULT 0,
    "available_pickup_locations" "jsonb" DEFAULT '[]'::"jsonb",
    "available_return_locations" "jsonb" DEFAULT '[]'::"jsonb",
    CONSTRAINT "cars_year_check" CHECK (("year" >= 1990))
);


ALTER TABLE "public"."cars" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."favorites" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "car_id" "uuid" NOT NULL,
    "created_at" timestamp without time zone DEFAULT "now"()
);


ALTER TABLE "public"."favorites" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."logs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid",
    "action" character varying(255) NOT NULL,
    "entity_type" character varying(50),
    "entity_id" "uuid",
    "details" "text",
    "created_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."logs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."notifications" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "title" character varying(255) NOT NULL,
    "message" "text" NOT NULL,
    "type" character varying(50),
    "is_read" boolean DEFAULT false,
    "created_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."notifications" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rentals" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "customer_id" "uuid" NOT NULL,
    "car_id" "uuid" NOT NULL,
    "start_date" "date" NOT NULL,
    "end_date" "date" NOT NULL,
    "total_price" numeric(10,2) NOT NULL,
    "status" "public"."rental_status" DEFAULT 'reserved'::"public"."rental_status",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "pickup_location" character varying(255),
    "return_location" character varying(255)
);


ALTER TABLE "public"."rentals" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."reviews" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "rental_id" "uuid" NOT NULL,
    "car_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "rating" integer NOT NULL,
    "comment" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "reviews_rating_check" CHECK ((("rating" >= 1) AND ("rating" <= 5)))
);


ALTER TABLE "public"."reviews" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."users" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "first_name" character varying(100) NOT NULL,
    "last_name" character varying(100) NOT NULL,
    "email" character varying(255) NOT NULL,
    "password_hash" character varying(255) NOT NULL,
    "phone" character varying(50),
    "role" "public"."user_role" NOT NULL,
    "license_number" character varying(50),
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."users" OWNER TO "postgres";


ALTER TABLE ONLY "public"."agencies"
    ADD CONSTRAINT "agencies_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."car_images"
    ADD CONSTRAINT "car_images_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."cars"
    ADD CONSTRAINT "cars_license_plate_key" UNIQUE ("license_plate");



ALTER TABLE ONLY "public"."cars"
    ADD CONSTRAINT "cars_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."favorites"
    ADD CONSTRAINT "favorites_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."logs"
    ADD CONSTRAINT "logs_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."notifications"
    ADD CONSTRAINT "notifications_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rentals"
    ADD CONSTRAINT "rentals_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."reviews"
    ADD CONSTRAINT "reviews_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."reviews"
    ADD CONSTRAINT "unique_rental_review" UNIQUE ("rental_id");



ALTER TABLE ONLY "public"."favorites"
    ADD CONSTRAINT "unique_user_car_favorite" UNIQUE ("user_id", "car_id");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_email_key" UNIQUE ("email");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_license_number_key" UNIQUE ("license_number");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_pkey" PRIMARY KEY ("id");



CREATE INDEX "idx_agencies_user_id" ON "public"."agencies" USING "btree" ("user_id");



CREATE INDEX "idx_car_images_car_id" ON "public"."car_images" USING "btree" ("car_id");



CREATE INDEX "idx_cars_agency_id" ON "public"."cars" USING "btree" ("agency_id");



CREATE INDEX "idx_cars_availability" ON "public"."cars" USING "btree" ("availability_status");



CREATE INDEX "idx_cars_category" ON "public"."cars" USING "btree" ("category");



CREATE INDEX "idx_favorites_car_id" ON "public"."favorites" USING "btree" ("car_id");



CREATE INDEX "idx_favorites_user_id" ON "public"."favorites" USING "btree" ("user_id");



CREATE INDEX "idx_logs_entity_type" ON "public"."logs" USING "btree" ("entity_type");



CREATE INDEX "idx_logs_user_id" ON "public"."logs" USING "btree" ("user_id");



CREATE INDEX "idx_notifications_user_id" ON "public"."notifications" USING "btree" ("user_id");



CREATE INDEX "idx_rentals_car_id" ON "public"."rentals" USING "btree" ("car_id");



CREATE INDEX "idx_rentals_customer_id" ON "public"."rentals" USING "btree" ("customer_id");



CREATE INDEX "idx_rentals_status" ON "public"."rentals" USING "btree" ("status");



CREATE INDEX "idx_reviews_car_id" ON "public"."reviews" USING "btree" ("car_id");



CREATE INDEX "idx_reviews_rental_id" ON "public"."reviews" USING "btree" ("rental_id");



CREATE INDEX "idx_reviews_user_id" ON "public"."reviews" USING "btree" ("user_id");



CREATE OR REPLACE TRIGGER "trg_update_car_review_stats" AFTER INSERT OR DELETE OR UPDATE ON "public"."reviews" FOR EACH ROW EXECUTE FUNCTION "public"."update_car_review_stats"();



CREATE OR REPLACE TRIGGER "update_agency_review_stats_trigger" AFTER INSERT OR DELETE OR UPDATE ON "public"."reviews" FOR EACH ROW EXECUTE FUNCTION "public"."update_agency_review_stats"();



ALTER TABLE ONLY "public"."agencies"
    ADD CONSTRAINT "agencies_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."car_images"
    ADD CONSTRAINT "car_images_car_id_fkey" FOREIGN KEY ("car_id") REFERENCES "public"."cars"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."cars"
    ADD CONSTRAINT "cars_agency_id_fkey" FOREIGN KEY ("agency_id") REFERENCES "public"."agencies"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."favorites"
    ADD CONSTRAINT "fk_favorites_car" FOREIGN KEY ("car_id") REFERENCES "public"."cars"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."favorites"
    ADD CONSTRAINT "fk_favorites_user" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."reviews"
    ADD CONSTRAINT "fk_review_car" FOREIGN KEY ("car_id") REFERENCES "public"."cars"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."reviews"
    ADD CONSTRAINT "fk_review_rental" FOREIGN KEY ("rental_id") REFERENCES "public"."rentals"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."reviews"
    ADD CONSTRAINT "fk_review_user" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."logs"
    ADD CONSTRAINT "logs_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id");



ALTER TABLE ONLY "public"."notifications"
    ADD CONSTRAINT "notifications_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rentals"
    ADD CONSTRAINT "rentals_car_id_fkey" FOREIGN KEY ("car_id") REFERENCES "public"."cars"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rentals"
    ADD CONSTRAINT "rentals_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "public"."users"("id") ON DELETE CASCADE;





ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";


GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";

























































































































































GRANT ALL ON FUNCTION "public"."update_agency_review_stats"() TO "anon";
GRANT ALL ON FUNCTION "public"."update_agency_review_stats"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_agency_review_stats"() TO "service_role";



GRANT ALL ON FUNCTION "public"."update_car_review_stats"() TO "anon";
GRANT ALL ON FUNCTION "public"."update_car_review_stats"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_car_review_stats"() TO "service_role";


















GRANT ALL ON TABLE "public"."agencies" TO "anon";
GRANT ALL ON TABLE "public"."agencies" TO "authenticated";
GRANT ALL ON TABLE "public"."agencies" TO "service_role";



GRANT ALL ON TABLE "public"."car_images" TO "anon";
GRANT ALL ON TABLE "public"."car_images" TO "authenticated";
GRANT ALL ON TABLE "public"."car_images" TO "service_role";



GRANT ALL ON TABLE "public"."cars" TO "anon";
GRANT ALL ON TABLE "public"."cars" TO "authenticated";
GRANT ALL ON TABLE "public"."cars" TO "service_role";



GRANT ALL ON TABLE "public"."favorites" TO "anon";
GRANT ALL ON TABLE "public"."favorites" TO "authenticated";
GRANT ALL ON TABLE "public"."favorites" TO "service_role";



GRANT ALL ON TABLE "public"."logs" TO "anon";
GRANT ALL ON TABLE "public"."logs" TO "authenticated";
GRANT ALL ON TABLE "public"."logs" TO "service_role";



GRANT ALL ON TABLE "public"."notifications" TO "anon";
GRANT ALL ON TABLE "public"."notifications" TO "authenticated";
GRANT ALL ON TABLE "public"."notifications" TO "service_role";



GRANT ALL ON TABLE "public"."rentals" TO "anon";
GRANT ALL ON TABLE "public"."rentals" TO "authenticated";
GRANT ALL ON TABLE "public"."rentals" TO "service_role";



GRANT ALL ON TABLE "public"."reviews" TO "anon";
GRANT ALL ON TABLE "public"."reviews" TO "authenticated";
GRANT ALL ON TABLE "public"."reviews" TO "service_role";



GRANT ALL ON TABLE "public"."users" TO "anon";
GRANT ALL ON TABLE "public"."users" TO "authenticated";
GRANT ALL ON TABLE "public"."users" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";































