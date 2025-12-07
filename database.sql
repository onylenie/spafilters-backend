d--
-- PostgreSQL database dump
--

-- Dumped from database version 16.2
-- Dumped by pg_dump version 16.3

-- Started on 2025-11-25 01:44:20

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 226 (class 1259 OID 147965)
-- Name: ConfirmedTypes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."ConfirmedTypes" (
    "ID" integer NOT NULL,
    description text
);


ALTER TABLE public."ConfirmedTypes" OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 147964)
-- Name: ConfirmedTypes_ID_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public."ConfirmedTypes" ALTER COLUMN "ID" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public."ConfirmedTypes_ID_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 222 (class 1259 OID 147936)
-- Name: Filter; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Filter" (
    "ID" integer NOT NULL,
    developer integer NOT NULL,
    messagetype integer NOT NULL,
    description text NOT NULL,
	URL text NOT NULL
);


ALTER TABLE public."Filter" OWNER TO postgres;

--
-- TOC entry 216 (class 1259 OID 147888)
-- Name: MessageTypes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."MessageTypes" (
    "ID" integer NOT NULL,
    description text NOT NULL
);


ALTER TABLE public."MessageTypes" OWNER TO postgres;

--
-- TOC entry 215 (class 1259 OID 147887)
-- Name: MessageTypes_ID_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public."MessageTypes" ALTER COLUMN "ID" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public."MessageTypes_ID_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 224 (class 1259 OID 147949)
-- Name: Messages; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Messages" (
    "ID" integer NOT NULL,
    fromuser integer NOT NULL,
    tofilter integer NOT NULL,
    status integer NOT NULL,
    status2 integer NOT NULL,
    confirmed integer NOT NULL
);


ALTER TABLE public."Messages" OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 147948)
-- Name: Messages_ID_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public."Messages" ALTER COLUMN "ID" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public."Messages_ID_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 221 (class 1259 OID 147926)
-- Name: Scoreboard; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Scoreboard" (
    "ID" integer NOT NULL,
    allmsg integer,
    succesfullmsg integer,
    confirmedmsg integer
);


ALTER TABLE public."Scoreboard" OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 147896)
-- Name: UserTypes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."UserTypes" (
    "ID" integer NOT NULL,
    encode text NOT NULL
);


ALTER TABLE public."UserTypes" OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 147895)
-- Name: UserTypes_ID_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public."UserTypes" ALTER COLUMN "ID" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public."UserTypes_ID_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 220 (class 1259 OID 147912)
-- Name: Users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Users" (
    "ID" integer NOT NULL,
    type integer NOT NULL,
    login text NOT NULL,
    password text NOT NULL
);


ALTER TABLE public."Users" OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 147911)
-- Name: Users_ID_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public."Users" ALTER COLUMN "ID" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public."Users_ID_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 4838 (class 0 OID 147965)
-- Dependencies: 226
-- Data for Name: ConfirmedTypes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."ConfirmedTypes" ("ID", description) FROM stdin;
1	Не проверено
2	На рассмотрении
3	Ошибочное заполнение
4	Подтверждено
\.


--
-- TOC entry 4834 (class 0 OID 147936)
-- Dependencies: 222
-- Data for Name: Filter; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Filter" ("ID", developer, messagetype, description) FROM stdin;
\.


--
-- TOC entry 4828 (class 0 OID 147888)
-- Dependencies: 216
-- Data for Name: MessageTypes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."MessageTypes" ("ID", description) FROM stdin;
1	Спам
\.


--
-- TOC entry 4836 (class 0 OID 147949)
-- Dependencies: 224
-- Data for Name: Messages; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Messages" ("ID", fromuser, tofilter, status, status2, confirmed) FROM stdin;
\.


--
-- TOC entry 4833 (class 0 OID 147926)
-- Dependencies: 221
-- Data for Name: Scoreboard; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Scoreboard" ("ID", allmsg, succesfullmsg, confirmedmsg) FROM stdin;
\.


--
-- TOC entry 4830 (class 0 OID 147896)
-- Dependencies: 218
-- Data for Name: UserTypes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."UserTypes" ("ID", encode) FROM stdin;
1	User
2	Developer
\.


--
-- TOC entry 4832 (class 0 OID 147912)
-- Dependencies: 220
-- Data for Name: Users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Users" ("ID", type, login, password) FROM stdin;
1	1	login	password
\.


--
-- TOC entry 4844 (class 0 OID 0)
-- Dependencies: 225
-- Name: ConfirmedTypes_ID_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."ConfirmedTypes_ID_seq"', 4, true);


--
-- TOC entry 4845 (class 0 OID 0)
-- Dependencies: 215
-- Name: MessageTypes_ID_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."MessageTypes_ID_seq"', 1, true);


--
-- TOC entry 4846 (class 0 OID 0)
-- Dependencies: 223
-- Name: Messages_ID_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Messages_ID_seq"', 1, false);


--
-- TOC entry 4847 (class 0 OID 0)
-- Dependencies: 217
-- Name: UserTypes_ID_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."UserTypes_ID_seq"', 2, true);


--
-- TOC entry 4848 (class 0 OID 0)
-- Dependencies: 219
-- Name: Users_ID_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Users_ID_seq"', 1, true);


--
-- TOC entry 4677 (class 2606 OID 147971)
-- Name: ConfirmedTypes ConfirmedTypes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ConfirmedTypes"
    ADD CONSTRAINT "ConfirmedTypes_pkey" PRIMARY KEY ("ID");


--
-- TOC entry 4673 (class 2606 OID 147942)
-- Name: Filter Filter_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Filter"
    ADD CONSTRAINT "Filter_pkey" PRIMARY KEY ("ID");


--
-- TOC entry 4663 (class 2606 OID 147894)
-- Name: MessageTypes MessageTypes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."MessageTypes"
    ADD CONSTRAINT "MessageTypes_pkey" PRIMARY KEY ("ID");


--
-- TOC entry 4675 (class 2606 OID 147953)
-- Name: Messages Messages_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Messages"
    ADD CONSTRAINT "Messages_pkey" PRIMARY KEY ("ID");


--
-- TOC entry 4671 (class 2606 OID 147930)
-- Name: Scoreboard Scoreboard_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Scoreboard"
    ADD CONSTRAINT "Scoreboard_pkey" PRIMARY KEY ("ID");


--
-- TOC entry 4665 (class 2606 OID 147902)
-- Name: UserTypes UserTypes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."UserTypes"
    ADD CONSTRAINT "UserTypes_pkey" PRIMARY KEY ("ID");


--
-- TOC entry 4669 (class 2606 OID 147918)
-- Name: Users Users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Users"
    ADD CONSTRAINT "Users_pkey" PRIMARY KEY ("ID");


--
-- TOC entry 4667 (class 2606 OID 147925)
-- Name: UserTypes uniqIDusertype; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."UserTypes"
    ADD CONSTRAINT "uniqIDusertype" UNIQUE ("ID");


--
-- TOC entry 4678 (class 2606 OID 147919)
-- Name: Users Usertype; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Users"
    ADD CONSTRAINT "Usertype" FOREIGN KEY (type) REFERENCES public."UserTypes"("ID");


--
-- TOC entry 4681 (class 2606 OID 147972)
-- Name: Messages confirmedStatuses; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Messages"
    ADD CONSTRAINT "confirmedStatuses" FOREIGN KEY (confirmed) REFERENCES public."ConfirmedTypes"("ID") NOT VALID;


--
-- TOC entry 4682 (class 2606 OID 147954)
-- Name: Messages fromUserMessage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Messages"
    ADD CONSTRAINT "fromUserMessage" FOREIGN KEY (fromuser) REFERENCES public."Users"("ID");


--
-- TOC entry 4680 (class 2606 OID 147943)
-- Name: Filter messageTypes; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Filter"
    ADD CONSTRAINT "messageTypes" FOREIGN KEY (messagetype) REFERENCES public."MessageTypes"("ID");


--
-- TOC entry 4683 (class 2606 OID 147959)
-- Name: Messages toFilterMessage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Messages"
    ADD CONSTRAINT "toFilterMessage" FOREIGN KEY (tofilter) REFERENCES public."Filter"("ID");


--
-- TOC entry 4679 (class 2606 OID 147931)
-- Name: Scoreboard userID; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Scoreboard"
    ADD CONSTRAINT "userID" FOREIGN KEY ("ID") REFERENCES public."Users"("ID") MATCH FULL ON DELETE CASCADE;


-- Completed on 2025-11-25 01:44:20

--
-- PostgreSQL database dump complete
--

