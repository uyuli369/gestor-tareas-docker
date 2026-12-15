--
-- PostgreSQL database dump
--

\restrict frVW6Iipe2njIE8HUhOfyO3gOEH7AcvsJIMte9ZbAcxRCokZdoQHfILmr7Apa32

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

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

ALTER TABLE IF EXISTS ONLY public.tasks DROP CONSTRAINT IF EXISTS tasks_pkey;
ALTER TABLE IF EXISTS public.tasks ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.tasks_id_seq;
DROP TABLE IF EXISTS public.tasks;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: tasks; Type: TABLE; Schema: public; Owner: tareas_user
--

CREATE TABLE public.tasks (
    id integer NOT NULL,
    title character varying(120) NOT NULL,
    description text DEFAULT ''::text,
    priority character varying(10) DEFAULT 'media'::character varying NOT NULL,
    done boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    due_date date,
    CONSTRAINT tasks_priority_check CHECK (((priority)::text = ANY ((ARRAY['alta'::character varying, 'media'::character varying, 'baja'::character varying])::text[])))
);


ALTER TABLE public.tasks OWNER TO tareas_user;

--
-- Name: tasks_id_seq; Type: SEQUENCE; Schema: public; Owner: tareas_user
--

CREATE SEQUENCE public.tasks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tasks_id_seq OWNER TO tareas_user;

--
-- Name: tasks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: tareas_user
--

ALTER SEQUENCE public.tasks_id_seq OWNED BY public.tasks.id;


--
-- Name: tasks id; Type: DEFAULT; Schema: public; Owner: tareas_user
--

ALTER TABLE ONLY public.tasks ALTER COLUMN id SET DEFAULT nextval('public.tasks_id_seq'::regclass);


--
-- Data for Name: tasks; Type: TABLE DATA; Schema: public; Owner: tareas_user
--

COPY public.tasks (id, title, description, priority, done, created_at, due_date) FROM stdin;
2	Entregar informe	Subir el PDF a la plataforma	media	f	2026-12-15 00:29:48.092734	2026-12-20
1	Estudiar Docker	Repasar imágenes, contenedores y volúmenes	alta	t	2026-12-15 00:29:48.092734	2026-12-17
4	Prueba defensa	importante	alta	f	2026-12-15 01:12:49.643574	2026-12-09
\.


--
-- Name: tasks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: tareas_user
--

SELECT pg_catalog.setval('public.tasks_id_seq', 4, true);


--
-- Name: tasks tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: tareas_user
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_pkey PRIMARY KEY (id);


--
-- PostgreSQL database dump complete
--

\unrestrict frVW6Iipe2njIE8HUhOfyO3gOEH7AcvsJIMte9ZbAcxRCokZdoQHfILmr7Apa32

