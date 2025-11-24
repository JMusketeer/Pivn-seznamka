-- Database generated with pgModeler (PostgreSQL Database Modeler).
-- pgModeler version: 1.1.0-beta1
-- PostgreSQL version: 16.0
-- Project Site: pgmodeler.io
-- Model Author: ---

-- Database creation must be performed outside a multi lined SQL file. 
-- These commands were put in this file only as a convenience.
-- 
-- object: piwko | type: DATABASE --
-- DROP DATABASE IF EXISTS piwko;
CREATE DATABASE piwko;
-- ddl-end --


-- object: public."user" | type: TABLE --
-- DROP TABLE IF EXISTS public."user" CASCADE;
CREATE TABLE public."user" (
	email varchar(100) NOT NULL,
	name varchar(100),
	surname varchar(100),
	faculty smallint,
	field varchar,
	semester smallint,
	fav_beer varchar,
	id_gender smallint,
	verified boolean,
	CONSTRAINT user_pk PRIMARY KEY (email)
);
-- ddl-end --
ALTER TABLE public."user" OWNER TO postgres;
-- ddl-end --

-- object: public.pub | type: TABLE --
-- DROP TABLE IF EXISTS public.pub CASCADE;
CREATE TABLE public.pub (
	id integer NOT NULL,
	name varchar,
	id_group integer,
	votes smallint,
	CONSTRAINT pub_pk PRIMARY KEY (id)
);
-- ddl-end --
ALTER TABLE public.pub OWNER TO postgres;
-- ddl-end --

-- object: public."group" | type: TABLE --
-- DROP TABLE IF EXISTS public."group" CASCADE;
CREATE TABLE public."group" (
	id integer NOT NULL,
	lock boolean,
	id_location integer,
	CONSTRAINT group_pk PRIMARY KEY (id)
);
-- ddl-end --
ALTER TABLE public."group" OWNER TO postgres;
-- ddl-end --

-- object: public.location | type: TABLE --
-- DROP TABLE IF EXISTS public.location CASCADE;
CREATE TABLE public.location (
	id integer NOT NULL,
	name varchar,
	CONSTRAINT location_pk PRIMARY KEY (id)
);
-- ddl-end --
ALTER TABLE public.location OWNER TO postgres;
-- ddl-end --

-- object: public.request | type: TABLE --
-- DROP TABLE IF EXISTS public.request CASCADE;
CREATE TABLE public.request (
	id integer NOT NULL,
	num_of_people smallint,
	num_of_beers smallint,
	id_location integer,
	same_gender boolean,
	email_user varchar(100),
	date date,
	id_group integer,
	CONSTRAINT request_pk PRIMARY KEY (id)
);
-- ddl-end --
ALTER TABLE public.request OWNER TO postgres;
-- ddl-end --

-- object: public.gender | type: TABLE --
-- DROP TABLE IF EXISTS public.gender CASCADE;
CREATE TABLE public.gender (
	id smallint NOT NULL,
	type varchar,
	CONSTRAINT gender_pk PRIMARY KEY (id)
);
-- ddl-end --
ALTER TABLE public.gender OWNER TO postgres;
-- ddl-end --

-- object: public.report_list | type: TABLE --
-- DROP TABLE IF EXISTS public.report_list CASCADE;
CREATE TABLE public.report_list (
	id smallint NOT NULL,
	name varchar,
	weight float,
	CONSTRAINT report_pk PRIMARY KEY (id)
);
-- ddl-end --
ALTER TABLE public.report_list OWNER TO postgres;
-- ddl-end --

-- object: gender_fk | type: CONSTRAINT --
-- ALTER TABLE public."user" DROP CONSTRAINT IF EXISTS gender_fk CASCADE;
ALTER TABLE public."user" ADD CONSTRAINT gender_fk FOREIGN KEY (id_gender)
REFERENCES public.gender (id) MATCH FULL
ON DELETE SET NULL ON UPDATE CASCADE;
-- ddl-end --

-- object: location_fk | type: CONSTRAINT --
-- ALTER TABLE public.request DROP CONSTRAINT IF EXISTS location_fk CASCADE;
ALTER TABLE public.request ADD CONSTRAINT location_fk FOREIGN KEY (id_location)
REFERENCES public.location (id) MATCH FULL
ON DELETE SET NULL ON UPDATE CASCADE;
-- ddl-end --

-- object: group_fk | type: CONSTRAINT --
-- ALTER TABLE public.pub DROP CONSTRAINT IF EXISTS group_fk CASCADE;
ALTER TABLE public.pub ADD CONSTRAINT group_fk FOREIGN KEY (id_group)
REFERENCES public."group" (id) MATCH FULL
ON DELETE SET NULL ON UPDATE CASCADE;
-- ddl-end --

-- object: location_fk | type: CONSTRAINT --
-- ALTER TABLE public."group" DROP CONSTRAINT IF EXISTS location_fk CASCADE;
ALTER TABLE public."group" ADD CONSTRAINT location_fk FOREIGN KEY (id_location)
REFERENCES public.location (id) MATCH FULL
ON DELETE SET NULL ON UPDATE CASCADE;
-- ddl-end --

-- object: user_fk | type: CONSTRAINT --
-- ALTER TABLE public.request DROP CONSTRAINT IF EXISTS user_fk CASCADE;
ALTER TABLE public.request ADD CONSTRAINT user_fk FOREIGN KEY (email_user)
REFERENCES public."user" (email) MATCH FULL
ON DELETE SET NULL ON UPDATE CASCADE;
-- ddl-end --

-- object: group_fk | type: CONSTRAINT --
-- ALTER TABLE public.request DROP CONSTRAINT IF EXISTS group_fk CASCADE;
ALTER TABLE public.request ADD CONSTRAINT group_fk FOREIGN KEY (id_group)
REFERENCES public."group" (id) MATCH FULL
ON DELETE SET NULL ON UPDATE CASCADE;
-- ddl-end --

-- object: public.report | type: TABLE --
-- DROP TABLE IF EXISTS public.report CASCADE;
CREATE TABLE public.report (
	id_report_list smallint,
	reported_user varchar,
	reporter_user varchar

);
-- ddl-end --
ALTER TABLE public.report OWNER TO postgres;
-- ddl-end --

-- object: report_list_fk | type: CONSTRAINT --
-- ALTER TABLE public.report DROP CONSTRAINT IF EXISTS report_list_fk CASCADE;
ALTER TABLE public.report ADD CONSTRAINT report_list_fk FOREIGN KEY (id_report_list)
REFERENCES public.report_list (id) MATCH FULL
ON DELETE SET NULL ON UPDATE CASCADE;
-- ddl-end --

-- object: reported_user_fk | type: CONSTRAINT --
-- ALTER TABLE public.report DROP CONSTRAINT IF EXISTS reported_user_fk CASCADE;
ALTER TABLE public.report ADD CONSTRAINT reported_user_fk FOREIGN KEY (reported_user)
REFERENCES public."user" (email) MATCH SIMPLE
ON DELETE CASCADE ON UPDATE CASCADE;
-- ddl-end --

-- object: reporter_user_fk | type: CONSTRAINT --
-- ALTER TABLE public.report DROP CONSTRAINT IF EXISTS reporter_user_fk CASCADE;
ALTER TABLE public.report ADD CONSTRAINT reporter_user_fk FOREIGN KEY (reporter_user)
REFERENCES public."user" (email) MATCH SIMPLE
ON DELETE CASCADE ON UPDATE CASCADE;
-- ddl-end --


