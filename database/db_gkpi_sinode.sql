--
-- PostgreSQL database dump
--

\restrict mzrNBeDDIoswVaNL2GFYhGEUiVcDGhQBNLKEsi02OetNxJVDTrwwJpAmVJiXCil

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: gereja; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA gereja;


--
-- Name: wilayah; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA wilayah;


--
-- Name: fn_jumlah_gereja_per_wilayah(integer); Type: FUNCTION; Schema: gereja; Owner: -
--

CREATE FUNCTION gereja.fn_jumlah_gereja_per_wilayah(p_id_wilayah integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    total INT;
BEGIN
    SELECT COUNT(*) INTO total
    FROM gereja.unit_gereja
    WHERE id_wilayah = p_id_wilayah;
    RETURN total;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: kegiatan_pendampingan; Type: TABLE; Schema: gereja; Owner: -
--

CREATE TABLE gereja.kegiatan_pendampingan (
    id_kegiatan integer NOT NULL,
    id_gereja integer NOT NULL,
    jenis_kegiatan character varying(100) NOT NULL,
    jadwal date,
    jumlah_sasaran integer,
    keterangan text,
    dikirim_oleh character varying(100)
);


--
-- Name: kegiatan_pendampingan_id_kegiatan_seq; Type: SEQUENCE; Schema: gereja; Owner: -
--

CREATE SEQUENCE gereja.kegiatan_pendampingan_id_kegiatan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kegiatan_pendampingan_id_kegiatan_seq; Type: SEQUENCE OWNED BY; Schema: gereja; Owner: -
--

ALTER SEQUENCE gereja.kegiatan_pendampingan_id_kegiatan_seq OWNED BY gereja.kegiatan_pendampingan.id_kegiatan;


--
-- Name: pendeta; Type: TABLE; Schema: gereja; Owner: -
--

CREATE TABLE gereja.pendeta (
    id_pendeta integer NOT NULL,
    nama_pendeta character varying(200) NOT NULL,
    no_telepon character varying(20)
);


--
-- Name: pendeta_id_pendeta_seq; Type: SEQUENCE; Schema: gereja; Owner: -
--

CREATE SEQUENCE gereja.pendeta_id_pendeta_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pendeta_id_pendeta_seq; Type: SEQUENCE OWNED BY; Schema: gereja; Owner: -
--

ALTER SEQUENCE gereja.pendeta_id_pendeta_seq OWNED BY gereja.pendeta.id_pendeta;


--
-- Name: unit_gereja; Type: TABLE; Schema: gereja; Owner: -
--

CREATE TABLE gereja.unit_gereja (
    id_gereja integer NOT NULL,
    id_wilayah integer,
    id_pendeta integer,
    nama_gereja character varying(200) NOT NULL,
    kategori character varying(50),
    alamat text,
    latitude numeric(12,8),
    longitude numeric(12,8),
    kabupaten character varying(100),
    CONSTRAINT unit_gereja_kategori_check CHECK (((kategori)::text = ANY ((ARRAY['Resort'::character varying, 'Jemaat Khusus'::character varying])::text[])))
);


--
-- Name: wilayah_operasional; Type: TABLE; Schema: wilayah; Owner: -
--

CREATE TABLE wilayah.wilayah_operasional (
    id_wilayah integer NOT NULL,
    nama_wilayah character varying(50) NOT NULL,
    cakupan_area text
);


--
-- Name: v_gereja_lengkap; Type: VIEW; Schema: gereja; Owner: -
--

CREATE VIEW gereja.v_gereja_lengkap AS
 SELECT g.id_gereja,
    w.nama_wilayah,
    g.nama_gereja,
    g.kategori,
    p.nama_pendeta,
    p.no_telepon,
    g.alamat,
    g.latitude,
    g.longitude
   FROM ((gereja.unit_gereja g
     JOIN wilayah.wilayah_operasional w ON ((g.id_wilayah = w.id_wilayah)))
     LEFT JOIN gereja.pendeta p ON ((g.id_pendeta = p.id_pendeta)));


--
-- Name: kegiatan_pendampingan id_kegiatan; Type: DEFAULT; Schema: gereja; Owner: -
--

ALTER TABLE ONLY gereja.kegiatan_pendampingan ALTER COLUMN id_kegiatan SET DEFAULT nextval('gereja.kegiatan_pendampingan_id_kegiatan_seq'::regclass);


--
-- Name: pendeta id_pendeta; Type: DEFAULT; Schema: gereja; Owner: -
--

ALTER TABLE ONLY gereja.pendeta ALTER COLUMN id_pendeta SET DEFAULT nextval('gereja.pendeta_id_pendeta_seq'::regclass);


--
-- Data for Name: kegiatan_pendampingan; Type: TABLE DATA; Schema: gereja; Owner: -
--

COPY gereja.kegiatan_pendampingan (id_kegiatan, id_gereja, jenis_kegiatan, jadwal, jumlah_sasaran, keterangan, dikirim_oleh) FROM stdin;
11	69	Penyuluhan Gizi Anak	2026-12-14	20	-	Elvita
12	69	penyuluhan Gizi anak	2026-12-08	15		Elvita
13	71	pendampingan balita	2026-12-08	15		Elvita
\.


--
-- Data for Name: pendeta; Type: TABLE DATA; Schema: gereja; Owner: -
--

COPY gereja.pendeta (id_pendeta, nama_pendeta, no_telepon) FROM stdin;
1	Pdt. Polin Sihombing, S.Th, MM, MTh	081375489588
2	Pdt. Edwin Sianipar, S.Th., MBA	081214797295
3	Pdt. Elvina Siregar, S.Th	081361494222
4	Pdt. Hotma RRH Aritonang, M. Th	081366334924
5	Pdt. Fannada M. Sinaga, M.Th	081375063936
6	Pdt. Ady Haryono Sianturi, S.Th	08126415331
7	Pdt. Emma Ronauli Simbolon, S.Si (Teol)	085353535331
8	Pdt. Erni. K. Hutauruk. M.Th	081397878377
9	Pdt. Herlina P. Simorangkir, S.Th	081376074055
10	Pdt. Jones Lumbantobing, S.Th	085277760521
11	Pdt. Nursanty Siregar, S.Th	081397145088
12	Pdt. Oloan Marbun, S.Th	082127075661
13	Pdt. HUM. Gultom, S.Th	085297730861
14	Pdt. Renold Gultom, S.Th	081376652668
15	Pdt. Henri Hutabarat, S.Th	082167628665
16	Pdt. Mangasi Tambunan, S.Th	01376355535
17	Pdt. Hendri Aritonang, S.Th	082275935964
18	Pdt. Lamhot Parlindungan Hutapea, S.Th	082284528918
19	Pdt. Natal Christian Hasudungan Manalu, S.Th	081270180005
20	Pdt. Lucius Siahaan, S.Th	\N
21	Pdt. Zulkarnain Siagian, M.Th	\N
22	Resort: Pdt. Jhon P Batubara, M.Th	081251007271
23	Pdt. Ade Trisna Hutabara, S.Th	085277195343
24	Pdt. Hendra P. Sipahutar	085358112177
25	Pdt. Juniar  Sarumaha, S.Th	082276780104
26	Pdt.Jhon Samuel Petra Tambunan	\N
27	Pdt. Pepry Candra Simanungkalit, S.Th	\N
28	Pdt. Jhon Piter Sirorangkir, DTh	081368950777
29	Pdt. Krista Siboro, S.Th	085358724344
30	Pdt. vik. DAVID KHARIS HAMONANGAN LUBIS, S.Th	081368327111
31	Pdt. Kumalasari Lumbantobing, M.Th	(061) 8223921
32	Pdt. Herman B Simanjuntak, M.PdK	082162322872
33	Pdt. Ojak Lubis, S.Th	081397778675
34	Pdt. Romauli Siahaan, S.Th	085296515510
35	Pdt. Irvan Hutasoit, M.Th	081362059905
36	Pdt. Kartini Simanjuntak, S.Th	081264487775
37	Pdt. Megauli R Aritonang, M.Th	081263886628
38	Pdt. Wilfrid Hutapea, S.Th	081360363675
39	Pdt. Gunawan Panjaitan, M.Th	081361423091
40	Pdt. Darma D. Aritonang, S.Th, MM	081370965838
41	Pdt.  Lena C Simbolon, M.Th	(061) 77847721
42	Pdt. Janri Simanjuntak, S.Th	081360474124
43	Pdt. Rostauli Sagala, S.Th	08126354531
44	Pdt. Horleng Selamat M Tampubolon, S.Th,.MM	081361449449
45	Pdt. Paian Nababan	081362441928
46	Pdt. Jojor Siregar, S.Th	081375990648
47	Pdt. Marthinus P Silalahi, S.Th	081362353451
48	Pdt. Untung Pranoto Hutabarat, S.Th. M.Min	081370777083
49	Pdt. Naomi Hutagalung, S.Th	0813375691146
50	Pdt. Maradong Nainggolan, M.Th	085364791964
51	Pdt. Sentosa Parapat, S.Th	081312452456
52	Pdt.RISMINI SIPAHUTARA, M.Th	\N
53	Pdt. Refi Lubis, S.Th	081361152942
54	Pdt. Toman mandohar M Tambunan	081376481548
55	Pdt. Try Cita U Simorangkir, S.Th	(0622) 340005
56	Pdt. Esra Fitri Lumbantobing, S.Th	01377356484
57	Pdt.Rudi Hartono Hutabarat,S.Th	085270046874
58	Pdt. Iyen MF. Sidauruk, S.Th	081262093294
59	Pdt. Martin Pangihutan Hutabarat, S.Th, MM	081260196108
60	Pdt.Chyntia R Nainggolan, S.Th	082163000040
61	Pdt. Hendra C. Simarmata, M.Th	085262997770
62	Pdt. Arenta Lasdiana Rumahorbo, M.Th	081263014433
63	Pdt. Ro. Sininta Hutabarat, M.Th	085358239135
64	Pdt. Paulus Silitonga, S.Th,.MA	081227686986
65	Pdt. Tubiran M.T. Simamora, M.Th	081361749872
66	Pdt. Victor Sitompul	\N
67	Pdt. Jontra M.Purba, M.Th	082166828007
68	Pdt.Ramayana Manurung,S.Th	081265345324
69	Pdt. Fritz Toman M. Sitompul, S.Th, MM	0813966369846
70	Pdt. Ferdi O Nainggolan, S.Si (Teol)	081370621102
71	Pdt. Aron Hutabarat, S.Th	085359453329
72	Pdt. Reinhard E. Situmeang, S.Th	\N
73	Pdt. Jhon Reni T Panjaitan, S.Th	081263232749
74	Pdt. Melkisedek Panggabean, S.Th	081361450294
75	Pdt. Marudur Pasuna Ruth Simanungkalit	0812-6480-0276
76	Pdt. Marliman Turnip	\N
77	Pdt RUTH GRAYA HUTABARAT,.Th	\N
78	Pdt.Renol Panuturi Sianturi,S.Th	\N
79	Pdt. Haslan Siregar, S.Th	\N
80	Pdt. Chandra T Sirait	\N
81	Pdt. Amosia M.T. Sianturi, S.Th	082168695964
82	Pdt. Peterson Noel Rajagukguk, S.Th	082285295659
83	Pdt. Hendra Moses Gultom, M.Th	08126572842
84	Pdt. Henry  Naibaho, S.Th	082365574146
85	Pdt. Yogi Tri P Simamora, S.Th	\N
86	Pdt. Lestina Hartini Hasibuan, M.Th	082167273840
87	Pdt. Tika S Purba, S.Th	082160724548
88	Pdt. Dame Juliana Situmorang, S.Th	082164450079
89	Pdt. Mirdat H Siahaan, S.Th MM	085261098322
90	Pdt. MARTA RETAN MANULLANG,. S.Th	082160350584
91	Pdt. Maringan Simbolon, S.Th	081361247267
92	Pdt. Bohal M. Silaban	081362023822
93	Pdt. Sanny Samosir	082165842248
94	Pdt. Tiar Mauli Sinambela, S.Th	\N
95	Pdt. Dewi Manalu, S.Th	\N
96	Pdt. Oki Hardani Lumban Gaol, S.Th	081262222500
97	Pdt.Amosia M.T.Sianturi,S.Th	\N
98	Pdt.David Martabe Hutabarat,S.Th	\N
99	Pdt. Petrus L. Hutauruk	081376777444
100	Pdt. MARUDUR P. R. SIMANUNGKALLT, S.Th	082252057961
101	Pdt. Effendi SABAM PARPUNGUAN	081213091189
102	Pdt. Dapot Parulian Napitupilu, S.Th	081261354909
103	Pdt. Betti Manurung, S.Th	085371995100
104	Pdt.J.B Hutabarat, S.Th., MM	\N
105	Pdt. Zoel Sihombing, S.Th	\N
106	Pdt. Antonio Hutagalung, S.Th	(0624)  316052
107	Pdt. Erril GH Rambe Manalu, S.Th	0813927500
108	Pdt. Pahot P Hutagalung, S.Th	082186356306
109	Pdt. Wage Hendro Freddy Sihombing, S.Th	081371075331
110	Pdt. Saut T. H. Simanjuntak, S.Th	081361772022
111	Pdt. Tika Sri Astuti Sidabalok, S.Th	\N
112	Pdt. Sentosa Parsaulian Rikardo Hutabarat, S.Th	082166374257
113	Pdt. Josua H Lumbangaol, S.Th	081375096041
114	Pdt. Daud Marsahata Simamora, S.Th	085371360291
115	Pdt. Marulitua H.M. Hutagalung, S.Si (teol)	085269809021
116	Pdt. Andri Hartono Simanjuntak, S.Th	082160687737
117	Pdt.Benny Hamonangan Hutagalung,S.Th	\N
118	Pdt. Novenrik G. L. Tambunan, S.Si	081256211170
119	Pdt. Jonson Marpaung, S.Th	081396667597
120	Pdt. Rianto Protes Pasaribu, M.Th	08119931977
121	Pdt. Ebta Kartika H Simanjuntak, S.Th	081376375752
122	Pdt. Binsar Manalu, S.Th	082365960937
123	Pdt. Maringan Hutagalung, S.Th	082173670645
124	Pdt. Santa Maria Hutapea, S.Th	082185693885
125	Pdt. Yohannes W B P Sihombing, S.Th	081260349594
126	Pdt. Risbe Mariboto br. Batubara	082161555865
127	Pdt. Agung S H Limbong, S.Th	\N
128	Pdt. Lasti Rani L. Sianipar, S.Th	082161239970
129	Pdt. Dirgos C. Lumbantobing, M.Th	081212562775
130	Pdt. Dani Firmanto Simanjuntak, M.Fil	\N
131	Pdt. Muliadi Simatupang, S.Th	082163737063
132	Pdt. Goklas C. Sianturi, S.Th	081376250004
133	Pdt. Mika Lumbantobing, S.Th	\N
134	Pdt. Sudir Anton Silaban, S.Th	082267890404
135	Pdt. Alberto V B Pasaribu, M.Th	\N
136	Pdt. Dedy Khapri Sirait, S.Th	082369521026
137	Pdt. Samuel Sitompul, S.Th	081376447860
138	Pdt. Martua Miktam Siburian, S.Th	\N
139	Pdt. Novita Martaulina Siregar, S.Th	\N
140	Pdt. Jhon Frazer J Pasaribu, S.Th	081263529123
141	Pdt. Venpri Lumban Gaol, S.Th	081361055019
142	Pdt. Daniel M. Pardede, S.Th	081320325151
143	Pdt. Elisa SP. Hutauruk,	081262039115
144	Pdt. Agus TM Lumbantoruan S.Th	081376612297
145	Pdt. Erik Sunando Sirait, S.Si, Teol	081361258367
146	Pdt. Janwandri Simamora, S.Th	085362220450
147	Pdt. Yohannes Nababan, S.Th	081392121126
148	Pdt. Nando Sinaga, S.Th	08124074305
149	Pdt. Sonia D Nainggolan, S.Th	08225587288
150	Pdt. Dwi P Simamora	082276066609
151	Pdt.Ronald Patiar Hutabarat,S.Th	\N
152	Pdt.Rapma Uli Hutauruk,S.Th	\N
153	Pdt. Obed Edom Situmorang, S.Th	\N
154	Pdt. Debby Juliana Nababan, S.Th	\N
155	Pdt. Berkat A. Sihombing, S.Th	082264331699
156	Pdt. Nenny S Pasaribu, S.Th	081380250777
157	Pdt. Demak Siregar, S.Th	081265509967
158	Pdt. Karolina Sihombing, S.Th	085265903944
159	Pdt. Ridwan Sinaga	081362292776
160	Pdt. Junus Situmorang, S.Th	081361618656
161	Pdt.Sri Devita Hutasoit, S.Th	085360896787
162	Pdt. Josua Pribadi Hasibuan, S.Th	085276551267
163	Pdt. Benny  Hutabarat, S.Th	081370577647
164	Pdt. Charlen DP. Napitupulu, S.Th	081370440729
165	Pdt. Rikki M. Siregar,	081264462181
166	Pdt. Yehezkiel Sitinjak, S.Th	082328092718
167	Pdt. Bayu TS. Siahaan, S.Th	082360128835
168	Pdt. Miryam Golda Tambunan, S.Th	\N
169	Pdt. Harrison SH. Banuarea, S.Th	081376515650
170	Pdt. Jatiroy B Pasaribu, S.Th	085296444181
171	Pdt. Dekson S. Doloksaribu, M.Th	081376587447
172	Pdt. Dalton Simanullang,S.Th	(0632) 341962
173	Pdt. Joel Ompusunggu, S.Th	085277014779
174	Pdt. Arenta Rumahorbo, M.Th	081269377735
175	Pdt. Geremiah P Siregar, S.Th	081361539262
176	Pdt. Dorlan Simanungkalit	0813-6242-0591
177	Pdt. Citra Lestari Simbolon	0812-6088-9799
178	Pdt.Juan Fridolin Manurung,S.Th	\N
179	Pdt. Sumitro Silitonga	\N
180	Pdt. Untung Transiswanto, S.Th	085228667228
181	Pdt. Arif P. Simangunsong, S.Th	081396662281
182	Pdt. Walsen M.Napitu, S.Th	081373838370
183	Pdt. Samuel REINHARD PARULIAN ARITONANG, S.Si	082286746363
184	Pdt.  Sabar W. Tambunan, S.Th	085271812211
185	Pdt. Sastra Marito Sihite, S.Th	08127436011
186	Pdt. Tulus Elrio Tinambunan, S.Th	081286285318
187	Pdt. James Roy Nessius R. Sitanggang, S.Th	0741 – 583676
188	Pdt. Maston Silitonga, S.Th	\N
189	Pdt. Rouly Betaria Marpaung, S.Th	082294727374
190	Pdt. Dedi Stiady Silaban, S.Th	081361932006
191	Pdt. Indra Immanuel Silalahi, S.Th	08216388944
192	Pdt. Chandra T.Sirait, S.Th	085276800481
193	Pdt. Dermawan Franciska Sianipar, S.Th	082214482015
194	Pdt. Mandro H Manurung, S.Th	081396408804
195	Pdt. Parinduan Tambunan, S.Th	081164040446
196	Pdt. David Firman Yanus Larosa, S.Th	081365603833
197	Pdt. Sembiyun Hutabarat, S.Th	0823-7009-0087
198	Pdt. Thamrin Simatupang, S.Th	081379171733
199	Pdt. Agustina Tambunan, S.Th	085271536119
200	Pdt. Jehu Pekpahan, S.Th	085270506972
201	Pdt. Erikson Sinaga, S.Th	085296245946
202	Pdt. Tulus Bakti Tambunan	081366073933
203	Pdt. Abadi Simaremare, S.Th	081361570430
204	Pdt. Supran SP. Napitupulu, S.Th	082168478239
205	Pdt. Polmaria Panjaitan, S.Th	081275098118
206	Pdt. Haposan Manalu	081375882303
207	Pdt. Jention V. Sihite, M.Th	\N
208	Pdt. Pdt. SAHAT D.T. TAMPUBOLON, S.Th	085266633577
209	Pdt. Sahat DT. Tampubolon, S.Th	081375663873
210	Plt. Pdt simon AK. Manurung	081370012511
211	Pdt. Fristson Q Joi Tambunan, S.Th	081376863686
212	Pdt. Roberto YMT Lumbantobing, S.Th	081375352216
213	Pdt. Abdon Pakpahan	081264060901
214	Pdt. Roberto Naibaho, S.TH	081288288938
215	Pdt. Sopiandaya Sipahutar, S.Th	081361440870
216	Pdt. Hendri Marpaung, M.Th	081219113755
217	Pdt. H.Jonathan Sitinjak	081260437993
218	Pdt.Pardomuan Naibaho,S.Th	\N
219	Pdt.Ronal S Aritonang	\N
220	Pdt. Ebta Panjaitan, S.Th	\N
221	Pdt. Ganda H Tobing, S.Th	081375663986
222	Pdt. Sutan Parlindungan Pasaribu, M.Th	081276644317
223	Pdt. Ganda Aritonang, S.Th	081397578926
224	Pdt. Jefron Lumbanbatu, M.Si.Teol	082376700041
225	Pdt. Hidayat F H Pasaribu, S.Th	081397906685
226	Pdt. JUPRIANTO HUTABARAT, .STh	\N
227	Pdt. Rustam Efendi Pasaribu, M.Th	\N
228	Pdt. Rajaslin PBT. Situmorang, S.Th	\N
229	Pdt. Elia Pranata Situmorang, S.Th	\N
230	Pdt. Erika Resta U Siregar, S.Th	\N
231	Pdt. Gomgom M Sihombing,S.Th	\N
232	Pdt. Theodorus B. Sibarani, S.Si., M.Kesos	08126543513
233	Pdt. Lofty Leader Sihotang, M.Th	087841723303
234	Pdt. Anthony MH Lumbantobing, S.Th	081219295722
235	Pdt. Radot L.Gultom, S.Th.MA	081378158851
236	Pdt. Lucia J. br. Lumbantobing, M.Th	082156644239
237	Pdt. Ratna Dewi Simanungkalit, S.Th	085262264224
238	Pdt. Ferry Mustopo Sihombing, M.Th	081328262328
239	Pdt. Haposan Sahat P Hutapea, S.Th	081385760073
240	Pdt. Marbin S J Lumbantobing	081350176683
241	Pdt. Julika Sinta Marito Sitorus, S.Th	081317019571
242	Pdt. Baha Pasaribu, M.Th	085270110466
243	Pdt. Dormauli D.A. Gultom, S.Th	081396217074
244	Pdt. Ikotison Marpaung, S.Th	081225102466
245	Pdt. Sahala Sitompul, M.Div. M.M	082166245560
246	Pdt. Martauli Manurung, S.Th	085262548186
247	Pdt. Erikson J.P. Hutabarat	082112304213
248	Pdt. L. B. SUGIARTO, S.Si [Teol]	082184371024
249	Pdt. Tri Novelia Sinaga, S.Th	082363444392
250	Pdt. Helmy Thontji Seipatitura, S.Th	081214348242
251	Pdt. Sardion Saragih, S.Th	\N
252	Res. Tangerang Banten	081378154306
253	Pdt. Hajopan S M Manik,M.Th	081362086000
254	Pdt. Putri Shara Siagian, S.Th	081370621177
255	Pdt. Leo San Jaksen Manik, M.Th	085371764723
256	Pdt. Daniel Pasca Putra Lubis, S.Th	\N
257	Pdt. Edy Saputra Simamora, S.Th,. M.Si	\N
258	Pdt.Riana Kartika Hutabarat	\N
259	Pdt. Faren Jimmy R. Simangunsong, S.Si	\N
\.


--
-- Data for Name: unit_gereja; Type: TABLE DATA; Schema: gereja; Owner: -
--

COPY gereja.unit_gereja (id_gereja, id_wilayah, id_pendeta, nama_gereja, kategori, alamat, latitude, longitude, kabupaten) FROM stdin;
1	1	1	JEMAAT KHUSUS SIDORAME	Jemaat Khusus	Jln. Pelita II No.115A Sidorame Medan, 20236	3.61052220	98.69215705	\N
2	1	2	JEMAAT KHUSUS Gang Sado – Gang Sado	Jemaat Khusus	Jl. Keruntung No. 34A, Sidorejo, Medan, 20222	3.60636830	98.69783991	\N
3	1	3	JEMAAT KHUSUS  GLUGUR DARAT	Jemaat Khusus	Jln. Gunung Seulawah, No. 10 Glugur – Medan	3.61643321	98.67864573	\N
4	1	4	JEMAAT KHUSUS SENTOSA	Jemaat Khusus	Jl. Panglima No. 13, Medan, 20233	3.59919065	98.70259561	\N
5	1	5	JEMAAT KHUSUS  PULU BRAYAN	Jemaat Khusus	Jl. Purwosari Gg. Baru Komp Zipur, Medan,	3.63319850	98.68067108	\N
6	1	6	RESORT BELAWAN I – Belawan	Resort	Jln.Pelabuhan II Gang Gereja, Belawan	3.74034068	98.63618589	\N
7	1	7	RESORT BELAWAN  II – Pulau Sicanang	Resort	Kompleks GKPI Pulau Sicanang, Blok XXI, P.Sicanang,  Belawan 20416	3.75718105	98.65413110	\N
8	1	8	JEMAAT KHUSUS WAHIDIN BARU – Wahidin Baru	Jemaat Khusus	Jl. Negara  No. 24  Medan,  Tel.	3.59156832	98.70605178	\N
9	1	9	JEMAAT KHUSUS  CINTA  DAMAI	Jemaat Khusus	Jl. Pendidikan No. 80 Cinta Damai - Medan	3.59758474	98.61448737	\N
10	1	10	JEMAAT KHUSUS SEI AGUL	Jemaat Khusus	Jl. Orde Baru No. 38,  Medan,  20117	3.60452900	98.65991397	\N
11	1	11	JEMAAT KHUSUS SEI PUTIH	Jemaat Khusus	Jl. Mistar No. 20, Komplex GKPI, Medan  20153	3.59205523	98.65001428	\N
12	1	12	JEMAAT KHUSUS TELADAN HELVETIA	Jemaat Khusus	Jl. Beringin Jaya No.11 DesaTeladan Helvetia	3.60835556	98.63081548	\N
13	1	13	JEMAAT KHUSUS PERUMNAS HELVETIA	Jemaat Khusus	Komp GKPI, Jl. Aster Raya  No. 1, Medan	3.58361273	98.71495969	\N
14	1	14	JEMAAT KHUSUS BROMO	Jemaat Khusus	Jl.Bromo (Rawa Sembilang) No.25-A, Medan, 20216	3.57654045	98.71458680	\N
15	1	15	RESORT TANJUNG MULIA	Resort	Jl. Pematang Pasir Kawat 3 Ujung No. 75 Ling 22	3.61573108	98.67892790	\N
16	1	16	JEMAAT KHUSUS GRIYA MARTUBUNG	Jemaat Khusus	Jl. Tempirai Lestari 10, Blok V, No 347 Kel. Besar, Medan Labuhan, Medan 20251	3.69709913	98.68559434	\N
17	1	17	RESORT LANGKAT – MARTURIA BINJAI	Resort	Jl. Ikan Hiu Ujung, Komp. GKPI Marturia,  Binjei, 20731	3.60501115	98.50117562	\N
18	1	18	RESORT PANGKALAN BRANDAN	Resort	Jl. Dr. Wahidin, Komplex GKPI, Pangkalan Brandan	4.02334395	98.28399487	\N
19	1	19	JEMAAT KHUSUS Sei Semayang	Jemaat Khusus	Komp GKPI, Jl.Medan-Binjei Km13,8 Sei Semayang, Medan 20351	3.79588983	98.60187630	\N
20	1	20	JEMAAT KHUSUS BINJAI KOTA	Jemaat Khusus	Jl. Kenari Ujung No. 18  Binjai Timur  Komp. GKPI Binjai Kota	3.61605922	98.50010831	\N
21	1	21	RESORT IMMANUEL – MULIOREJO, SUNGGAL	Resort	Jl. Binjai Km.12,5 Gg. Kutilang No.12 Muliorejo.	3.61402920	98.57365228	\N
22	1	22	RESORT  ESTOMIHI	Resort	Jl. Kemiri Ujung No.12 Sukadono – Tanjung Gusta, Medan	3.61281750	98.62162034	\N
23	1	23	JEMAAT KHUSUS PERCUT SEI TUAN	Jemaat Khusus	Jl. Gereja Percut, Dusun VIII Desa Percut, Kec.Percut Sei Tuan – Deli Serdang 20371	3.68307592	98.76328145	\N
24	1	24	RESORT AGAPE MANDALA	Resort	Jl. Tangguk Bongkar VII No.86 Medan	3.58515248	98.71680222	\N
25	1	25	RESORT PERTAHANAN	Resort	Jl. Tombak No.66 E, Sidorejo Hilir, Kec. Medan Tembung, Kota Medan, Sumatera Utara 20222	3.61475756	98.70290654	\N
26	1	26	JEMAAT KHUSUS SAMPALI	Jemaat Khusus	JL.Bhayangkara-Kec.Medan Tembung 20221	3.69365168	98.64658354	\N
27	1	27	RESORT (PER) GEBANG	Resort	Jl. Sisimangaraja Km.72, Paluh Manis, Kec. Gebang, Kabupaten Langkat, Sumatera Utara	3.56218175	98.68846916	\N
28	2	28	RESORT MEDAN BARAT – Medan Kota	Resort	Komp. GKPI, Jl. Sriwijaya No. 9 Medan 20153,	3.57958763	98.66384321	\N
29	2	29	RESORT MEDAN BARU – Babura	Resort	Komplex GKPI, Jl. Sei Bah Bolon No.18,  Medan 20154	3.58015676	98.65453327	\N
30	2	30	RESORT PADANG BULAN - I	Resort	GKPI Pamen, Jl. Jamin Gintings, Padang Bulan, Medan 20155	3.56401441	98.66421798	\N
31	2	31	JEMAAT KHUSUS  KOSERNA	Jemaat Khusus	Jl. Sembada III No. 13, Komp Koserna, Padang.Bulan, Medan	3.54849363	98.63484464	\N
32	2	32	RESORT KWALA BEKALA	Resort	Komp.GKPI, Jl.Pintu Air IV/Jl.Qubah, Kwala Bekala, Medan	3.52991757	98.65443840	\N
33	2	33	JEMAAT KHUSUS TELADAN	Jemaat Khusus	Komp.GKPI, Jl. Stadion Teladan Gg.Gambar 78  Medan 20217	3.56689916	98.69659599	\N
34	2	34	JEMAAT KHUSUS SIMPANG LIMUN	Jemaat Khusus	Komp GKPI, Jl. Kemiri III No.20, Simp.Limun, Medan, 20218	3.55525284	98.69810372	\N
35	2	35	JEMAAT KHUSUS AIR BERSIH	Jemaat Khusus	Jl. Air Bersih  No. 27, Medan, 20217	3.55968968	98.69704631	\N
36	2	36	JEMAAT KHUSUS HORISAN	Jemaat Khusus	Jl. Garu IX, Komplex GKPI Horisan, Medan,	3.53914109	98.71108191	\N
37	2	37	JEMAAT KHUSUS MENTENG INDAH	Jemaat Khusus	Jl. Menteng VII Gg.Simalungun No 10 Medan, 20228	3.53389093	98.73413419	\N
38	2	38	JEMAAT KHUSUS MARTOBA MEDAN	Jemaat Khusus	Jl. Sisingamangaraja Km.10 No. 187 Komp GKPI – Medan,	3.53433128	98.73415171	\N
39	2	39	JEMAAT KHUSUS PERUMNAS II  MANDALA	Jemaat Khusus	Jl. Enggang IX/366 Perumnas II Mandala, Medan, 20226,	3.60418590	98.73021283	\N
40	2	40	JEMAAT KHUSUS PARSAORAN NAULI	Jemaat Khusus	Jl. Setia Budi No.207 Tj. Sari,  Medan	3.58902549	98.63407604	\N
41	2	41	JEMAAT KHUSUS MARINDAL	Jemaat Khusus	Jl. Kongsi Gg.Bahagia No.8 Marindal, Medan 20361	3.51702714	98.70282144	\N
42	2	42	RESORT PATUMBAK	Resort	Jl. Perjuangan III Patumbak  Medan	3.49870384	98.71434303	\N
43	2	43	RESORT RUKUN DAMAI	Resort	Jl. Gereja LK. IV No. 22, Sampali, Kel. Indra Kasih, Kec. Medan Tembung	3.61188835	98.69093151	\N
44	2	44	JEMAAT KHUSUS GLORIA SIMALINGKAR	Jemaat Khusus	Jln. Pinus Raya II No. 52, Perumnas Simalingkar, Medan	3.51904516	98.62980035	\N
45	2	45	RESORT  MARANATHA SIMALINGKAR	Resort	Jl. Damar 15 No. 8  Perumnas Simalingkar Medan	3.51219163	98.62430719	\N
46	2	46	RESORT SERDANG I – Pagar Jati	Resort	Jl. Sisingamangaraja 248  Pagar Jati, Lubuk Pakam 20518	3.56104352	98.89780024	\N
47	2	47	RESORT SERDANG II – Sei Karang	Resort	Sei Karang,Galang Deli Serdang	3.59178207	98.66934341	\N
48	2	48	JEMAAT KHUSUS LUBUK PAKAM KOTA	Jemaat Khusus	Jl. Medan Lubuk Pakam No. 34, Lubuk Pakam, 20156	3.55375305	98.87624671	\N
49	2	49	RESORT SERDANG III / BATANG KUIS	Resort	Jl. Laksamana 5 Batang Kuis, Deli Serdang	3.63642366	98.83309075	\N
50	2	50	RESORT TANJUNG MORAWA	Resort	Komp GKPI, Ds.Limau Manis  Dsn I Simp Armed T.Morawa	3.52325362	98.77798202	\N
51	2	51	JEMAT KHUSUS JALAN SIANTAR – LUBUK PAKAM	Resort	Jl. P.Siantar No.108 Lubuk Pakam, 20517	3.55599016	98.88339198	\N
52	2	52	RESORT JOHOR INDAH	Resort	JL.karya Perbatasan No.15,Medan	3.58712631	98.66294388	\N
81	4	81	RESORT  LAU MIL	Resort	Jl. Merdeka No. 22,Tiga Lingga – Dairi,	2.91355491	98.18971759	\N
82	4	82	RESORT  JUMARAMBA	Resort	Jl.Tiga Baru Komp.GKPI, Desa Jumaramba, Sumbul – Dairi, 22281	2.77477449	98.38310365	\N
83	4	83	RESORT SIDIKALANG I – Panji Bako	Resort	Jl. Sakti 1, Panji Bako Sidikalang – Dairi  22211	2.78705038	98.30069975	\N
84	4	\N	RESORT  SEMPUNG	Resort	Jl. Parongil–Sdkg,Lbn.Sihite, Sempung, Kec.LaeParira - Dairi 22262	2.85774878	98.14146994	\N
85	4	84	RESORT  TIGA BARU	Resort	Tiga Baru, Kec. Pegagan Hilir, Tiga Baru, Dairi,  22281	2.90020023	98.33097766	\N
86	4	85	RESORT  JUMATEGUH	Resort	Jl. Bunturaja  No. 146,   Jumateguh, Sidikalang – Dairi	2.81365667	98.10162520	\N
87	4	86	RESORT  SIDIKALANG II – Bandar Selamat	Resort	Komp.GKPI, Jl.Perdana No.37 Bdr.Selamat, Sidikalang 22251	2.74502071	98.31090212	\N
88	4	87	RESORT  TOGU HAMONANGAN – Ararat Sihorbo	Resort	Komp GKPI Sihorbo,  Kec.Siempat  Nempu, Kab. Dairi	2.84398539	98.16603358	\N
89	4	88	RESORT PARSAORAN NAULI	Resort	Komp GKPI Parsaoran Lbn Sinambela, Sosor Lontung No.20 Kec. Siempat Nempu, Dairi	2.77513908	98.27533781	\N
90	4	89	JEMAAT KHUSUS SIDIKALANG KOTA	Jemaat Khusus	Jl. Sakti 1, Sidikalang – Dairi  22211	2.75752790	98.30625636	\N
91	4	90	RESORT   Pakpak Barat	Resort	Jl. T. Rianus Banuarea Salak napasengkut, Kab. Pakpak Barat	2.75874944	98.30625609	\N
92	4	91	JEMAAT KHUSUS KABANJAHE	Jemaat Khusus	Jl. Pahlawan  No.14,  Kabanjahe	3.10165947	98.49258782	\N
93	4	92	RESORT  KUTACANE – Kuta Tengah	Resort	Kompl.GKPI, KutaTanah Baru, Kec.Lawe Sigalagala, Kab.Aceh Tenggara	3.51449132	97.82764061	\N
94	4	93	RESORT BERASTAGI	Resort	Jl. Gundaling Gg.Ikuten No. 3,  Kompleks GKPI, Brastagi	3.25042246	98.50712694	\N
95	4	94	RESORT LAU BALENG	Resort	Jl. Renun, Gg. Silver  Kec. Lau Baleng, 22164	3.28107464	97.96315037	\N
96	4	95	RESORT SUMBUL	Resort	Jl. Sisingamangaraja No.340 Kec. Sumbul – Kab. Dairi	2.77822395	98.38949533	\N
97	4	96	RESORT (Pers) TANJUNG BERINGIN	Resort	Komp. GKPI Tj. Beringin Jl. Medan Sidikalang Tj. Beringin Kec. Sumbul –Dairi 22281	2.75923335	98.44774510	\N
98	4	97	RESORT LAU MIL	Resort	Dusun Lau Mil Gereja.Desa Lau Mil-Kec.Tiga Lingga-Kabupaten Dairi-SUMUT 22252	2.94274514	98.19092672	\N
99	4	98	RESORT TIGA LINGGA	Resort	JL.Merdeka No.22 Tiga Lingga-Dairi	2.94953226	98.21976129	\N
100	5	99	JEMAAT KHUSUS KISARAN	Jemaat Khusus	Komplex GKPI, Jl. W.R. Supratman No. 17, Kisaran 21221	2.98994725	99.62365808	\N
101	5	100	RESORT INDRAPURA	Resort	Jl. Syarifuddin No. 127, Indrapura – 21256	3.28418403	99.37029626	\N
102	5	101	RESORT TANJUNG BALAI	Resort	Jl. A.A. Ibrahim, Komplex GKPI, Tanjung Balai,  21311	2.96465907	99.80636425	\N
103	5	102	RESORT BATUBARA – Sei Bejangkar	Resort	Komplex GKPI, Desa Siajam, Sei Bejangkar 21252	3.21330731	99.55941072	\N
104	5	103	RESORT PULAU RAJA	Resort	Komp GKPI Padang Mahondang,  Kec. Aek Kuasan – Asahan, 21273	2.56565804	99.65262081	\N
105	5	104	RESORT RAWANG–KISARAN  – Rawang	Resort	GKPI Pasar VII Kp Rawang, Kec.Rawang Panca Arga–Asahan 21264	3.12582578	99.66336173	\N
106	5	105	RESORT DESA GAJAH	Resort	Komplex GKPI, Jl. Gereja, Desa Gajah – Asahan	3.16026047	99.60072572	\N
107	5	106	RESORT TANJUNG LEDONG	Resort	Komplex GKPI, Tanjung Leidong, 21475	3.01130218	99.80716805	\N
108	5	107	RESORT RANTAU PARAPAT KOTA	Resort	Jl. Singosari  No. 1, Rantau Prapat, 21412	2.09574321	99.82212942	\N
109	5	108	JEMAAT KHUSUS AEK KANOPAN	Jemaat Khusus	Jl. Serma Ghazali Sinaga  No. 29,  Aek Kanopan, 21457	2.56667626	99.65265300	\N
110	5	109	RESORT IMMANUEL AEK NABARA	Resort	Jl. Bambu Kuning, Komplex GKPI,  Aek Nabara,21462	2.07754403	99.87231993	\N
111	5	110	RESORT CIKAMPAK	Resort	Jl. Torganda No. 3,  Komplex GKPI Cikampak di Cikampak, Kec. Kota Pinang	1.79506296	100.19862201	\N
112	5	111	RESORT SONO MARTANI	Resort	d/a. SLTP Neg. III, Kualuh Hulu, Sono Martani – Aek Kanopan, 21457	2.56967190	99.86600695	\N
113	5	112	RESORT DAMULI	Resort	d/a. Jl. Serma Ghazali Sinaga No. 29  Aek Kanopan,  21457	2.49557187	99.62430613	\N
114	5	113	RESORT PAMINGKE	Resort	Dusun Hapoltahan Nauli, Desa Pangkalan, Kec. Aek Natas  Kab. Labuhan Batu Sumut	2.42078163	99.75202058	\N
115	5	114	RESORT TANJUNG HALOBAN	Resort	Jl.Besar Negeri Lama Ajamu, Komp GKPI Tj Haloban, Kec.Bilah Hilir, Lab.Batu 21471	2.45026594	100.09122185	\N
116	5	115	RESORT KOTA PINANG	Resort	Kota Pinang – Labuhan Batu	1.96831864	100.08752058	\N
117	5	116	JEMAAT KHUSUS LIMA PULUH	Jemaat Khusus	Jl Nirmala 1 Lingkungan VII Perum Indah Permai – Limapuluh, Kab. Batubara	3.18192895	99.42155437	\N
118	5	117	RESORT SIGAMBAL	Resort	JL.Amaliyah Kel.Sigambal,Kec. Rantau selatan,Kab.Labuhanbatu	2.04429117	99.87451533	\N
119	6	118	RESORT  PEARAJA	Resort	Jl. Sisingamangaraja No. 108-B  Tarutung, TAPUT 22412	2.13406284	98.18134461	\N
120	6	119	JEMAAT KHUSUS HUTAGALUNG	Jemaat Khusus	Kom GKPI Hutagalung,  Kec. Gaya Baru, Tarutung  TAPUT 22417	2.00520024	98.98211606	\N
121	6	120	RESORT SAITNIHUTA	Resort	Jl. Sutan Sumurung, Saitnihuta Tarutung, TAPUT 22411	2.03434057	98.97345688	\N
122	6	121	RESORT PARBUBU DOLOK	Resort	Komp Gereja GKPI Parbubu Dolok, Jl. Sibolga Km. 4 Tarutung  22413	2.01098482	98.96641851	\N
123	6	122	RESORT GULTOM	Resort	, Komplex GKPI Gultom, Rahut Bosi, Taput, 22472	1.99124935	99.21205928	\N
124	6	123	RESORT  PANGARIBUAN – Pakpahan	Resort	Komp  GKPI Pakpahan – Kec.Pangaribuan, Taput, 22472	2.01614416	99.16357594	\N
125	6	124	RESORT SIPOHOLON  I – Pasar Sipoholon	Resort	Pagar Sinondi Sipoholon, Tapanuli Utara	2.12256480	98.98365376	\N
126	6	125	RESORT  GAROGA – Natumingka	Resort	di Garoga – Tapanuli Utara	2.04670306	99.36192176	\N
127	6	126	RESORT SIPAHUTAR	Resort	Simpang Kompleks GKPI, SLTP Negeri I,  Sipahutar,  22471  Taput	2.12360540	99.08894195	\N
128	6	127	RESORT ONAN RUNGGU	Resort	Komplex GKPI Onan Runggu di Onan Runggu, Sipahutar, Taput, 22471	2.13471532	99.05157595	\N
129	6	128	RESORT SITOMPUL SANGKARAN	Resort	Sitompul Sangkaran, Tarutung, 22417 Taput	1.99716446	98.99572519	\N
130	6	129	JEMAAT KHUSUS  TARUTUNG KOTA	Jemaat Khusus	Jl. Raja Saul  L.Tobing, Komp GKPI,  Tarutung  22412	2.02478474	98.96637107	\N
131	6	130	RESORT ADIAN HOTING	Resort	Jl.Lintas Sibolga–Tarutung Km.41 Kec.Adianhoting–Taput 22461	1.86612102	98.90928347	\N
132	6	131	RESORT  PARTAHI NAULI – Parsaoran Nauli	Resort	Komp GKPI Parsaoran Nauli, Hutabarat - TARUTUNG	2.10431021	98.97564578	\N
133	6	132	JEMAAT KHUSUS PARBUBU	Jemaat Khusus	Kompleks GKPI, di Parbubu Sampuran, Tarutung, TAPUT 22413	2.00156307	98.96565120	\N
134	6	133	RESORT SIPOHOLON  II – Hutaraja	Resort	Komplex GKPI Hutaraja Pertanian, Kec. Sipoholon, Tarutung, 22452   Taput	2.15257607	98.96116524	\N
135	6	134	RESORT  SIMORANGKIR	Resort	Komp GKPI Simorangkir, Tarutung – Tapanuli Utara	2.02442345	99.00766759	\N
136	6	\N	JEMAAT KHUSUS PASAR SIPOHOLON	Jemaat Khusus	Jl. Pancasila ,Pangurasan Desa Hutauruk – Kec. Sipoholon - Taput	2.06602287	98.94531011	\N
137	6	135	RESORT  SIGOTOM	Resort	Kompleks GKPI Sigotom, Desa Parratusan, Kec. Pangaribuan, 22472	2.00976844	99.11274045	\N
138	6	136	RESORT  PANGALOAN	Resort	Jl. Lintas Tarutung - Sipirok, Komp.GKPI Pangaloan,Kec.Pahae-22465 Taput	1.81219300	99.08777597	\N
139	6	137	RESORT  PAHAE  I  –  Onan Hasang	Resort	Komplex GKPI Onan-Hasang di Onan Hasang, 22463	1.87196101	99.07204339	\N
140	6	138	RESORT  PAHAE  II – Sarulla	Resort	Komplex GKPI Sarulla, di Sarulla, TAPUT 22464	1.78774913	99.11275134	\N
141	6	139	RESORT  JANJI ANGKOLA	Resort	Komp.GKPI Janji Angkola, Desa Pardomuan Kec.Purbatua, Kab.Taput	1.77777288	99.11326624	\N
142	6	140	RESORT  SIGOMPULON	Resort	Jl. Gereja/Desa Lumban Dolok, Sigompulon, Kec.Pahae Julu–Taput  22463	1.84489777	99.04917437	\N
143	6	141	RESORT  PADANG SIDEMPUAN	Resort	Jl. Teuku Umar  No 144 Padang Sidempuan 22721 Tapsel	1.38297741	99.27500048	\N
144	6	142	RESORT TANO TOMBANGAN	Resort	Komp GKPI  Tanjung Medan, Desa Tanjung Medan , Kec. Tamtom Angkola, TAPSEL 22774.	1.12554330	99.39252785	\N
145	6	143	RESORT MARULI PADANG SIDEMPUAN	Resort	Jl.Teuku Umar Gg.Gereja No 20 Padang Sidempuan, Tapsel  22721	1.38015654	99.27863756	\N
146	6	144	JEMAAT KHUSUS SIBOLGA  KOTA	Jemaat Khusus	Jl. Pari No. 16 – 18, Sibolga, 22524  Tapteng	1.85025519	98.76902797	\N
147	6	145	RESORT  PASAR  TUKKA – Hutanabolon	Resort	,  di Hutanabolon,  Kec. Sibolga,  Pos  Pandan – Tap.Teng, 22651	1.60675151	98.90511582	\N
148	6	146	RESORT  PEARAJA PARGARUTAN	Resort	Jl. Sibolga-Barus Km 30,5  Sorkam, 22563,  Tapteng	1.97168629	98.60571261	\N
149	6	147	RESORT  SIBOLGA JULU	Resort	Jl.Jend M.Panggabean No10, Sibolga Utara, Tapteng 22511	1.74977568	98.78385305	\N
150	6	148	RESORT NAULI SIBOLGA – Aek Habil Sarudik	Resort	GKPI Aek Habil Sarudik,  Jl. Kuali Muara Pinang, Sibolga – Tapteng	1.72366641	98.80195620	\N
151	6	\N	RESORT PAHIEME –  SIBOLGA	Resort	Jl. Basung Godang Pahieme II Kec. Sorkam Barat Kab. Tap.Teng. 22563	1.91214842	98.57144337	\N
152	6	149	RESORT  PARSAORAN  RIANAULI	Resort	Jl.Naipospos Air Panas No. 7, Kotak Pos 1, Sipoholon 22452	2.14269928	98.90337847	\N
153	6	150	JEMAAT KHUSUS  HAPOLTAHAN	Jemaat Khusus	Jl. Raja Johanes, Hutabarat, Desa Hutabagasan – Tarutung – Tapanuli Utara,  Kode Pos: 22411 (Simpang Lapo Sona)	2.02978744	98.97701981	\N
154	6	151	RESORT SAUR NAULI PARGARUTAN	Resort	JL.Sibolga-Barus Km 30,5 Sorkam,22563,Tapteng.	1.92132988	98.62309138	\N
155	6	152	RESORT BARITA KASIH	Resort	JL.Marhusa Lumban siagian jae,Kec.Siatas barita-Tapanuli utara	2.00129201	98.99138266	\N
156	6	153	RESORT HUTABARAT - PARBAJU	Resort	jl. Pahae - Tarutung, Huta Barat, Kec. Pahae Julu, Kabupaten Tapanuli Utara, Sumatera Utara 22452	2.03757169	98.96504676	\N
157	6	154	Resort Lumban Ina-Ina	Resort	Lumban Ina Ina, Kec. Pagaran, Kabupaten Tapanuli Utara, Sumatera Utara	2.18544145	98.93428519	\N
158	7	155	RESORT  DOLOK SANGGUL I	Resort	Jl. Sentosa No. 57, Komp  BPDSU  Dolok Sanggul  22457	2.26114665	98.74892855	\N
159	7	156	RESORT  MARBUN POLLUNG – Parsingguran	Resort	SMP Negeri Pollung HUMBAHAS	2.35650791	98.76447402	\N
160	7	157	RESORT  ONAN GANJANG	Resort	Komplex GKPI Onan Ganjang, HUMBAHAS   22454	2.15832699	98.62870258	\N
161	7	158	RESORT  PAKKAT	Resort	Jl. Panigoran No. 25 Dsn. Parluasan, Ds. Pakkat Hauagong, Kec.Pakkat	2.15094308	98.47971618	\N
162	7	159	RESORT  SIBORONGBORONG LUMBAN INAINA	Resort	Komp GKPI Jl. Patuan Natigor, Siborongborong, Taput	2.19171497	98.93467608	\N
163	7	160	JEMAAT KHUSUS  DOLOK SANGGUL KOTA	Jemaat Khusus	Komp. GKPI, Jl. Veteran, Dolok Sanggul, 22457 Tel. (0633) 31013 HUMBAHAS	2.25752415	98.75118636	\N
164	7	161	RESORT  SINTA  NAULI  MARADE	Resort	Komp GKPI Sintanauli Marade, Kec.Pollung, Humbahas	2.31231724	98.73180898	\N
165	7	162	JEMAAT KHUSUS  SAROHA DOLOK SANGGUL	Jemaat Khusus	Komp.GKPI Saroha, Jl. Simarpinasa, Dolok Sanggul, Humbahas  22457	2.25764711	98.75125675	\N
166	7	163	JEMAAT KHUSUS  PANDUMAAN	Jemaat Khusus	di Pandumaan, Kec. Pollung – HUMBAHAS	2.32095602	98.70316521	\N
167	7	164	RESORT NAINGGOLAN	Resort	Komplex GKPI,  Jl. Merdeka, Nainggolan – Tobasa 22395	2.44353047	98.85979072	\N
168	7	165	RESORT  PANGURURAN – Buhit	Resort	Komp. GKPI Buhit, Pangururan – Tobasa 22392	2.61374664	98.69718045	\N
169	7	166	RESORT  SAGALA	Resort	Komp GKPI Sagala, Ginolat,  Kec.Sianjurmulamula, Sagala–22392	2.60777161	98.63123727	\N
170	7	167	RESORT AMBARITA	Resort	Jl. Raya Ambarita No. 43, Kec. Simanindo, Ambarita – Samosir  22395	2.67754224	98.83467814	\N
171	7	168	JEMAAT KHUSUS GALUNGAN SIMARMATA	Jemaat Khusus	Komp. GKPI, Galungan, Kec. Simanindo – Samosir	2.73585398	98.70354795	\N
172	7	169	RESORT  PORSEA – Porsea Kota	Resort	Jl. Pararung, Porsea – Toba 22382	2.42683206	99.15754630	\N
173	7	170	RESORT  HABINSARAN I – Parsoburan	Resort	Komp GKPI, Simpang III No.51,  Parsoburan–Tobasa 22383	2.35328436	99.08173022	\N
174	7	171	RESORT  BALIGE	Resort	Jl. G.H.M. Siahaan No.18,  Balige  – Tobasa 22315	2.33219130	99.07053758	\N
175	7	172	RESORT  PATANE	Resort	Komp GKPI Jl. Tanah Lapang, Porsea – Tobasa 22384	2.44282456	99.15182804	\N
176	7	173	RESORT  NARUMONDA	Resort	Komp.GKPI, Desa Narumonda II, Porsea – Tobasa	2.42765555	99.17531096	\N
177	7	174	JEMAAT KHUSUS MARANATHA TAMBUNAN	Jemaat Khusus	Komplex GKPI Tambunan, Balige – Tobasa	2.35197703	99.10043613	\N
178	7	175	RESORT  NASSAU – Parsoburan	Resort	Komp. GKPI Singkam Julu, Desa Lumban Rau Utara, Kec. Nassau	2.35712879	99.32601194	\N
179	7	176	RESORT PARANGINAN	Resort	Simpang III Bahalimbalo Kec. Paranginan Selatan, Kabupaten Humbang Hasundutan	2.30403769	98.93553181	\N
180	7	\N	JEMAAT KHUSUS PANGURURAN	Jemaat Khusus	Jl. Tanah Lapang, Kelurahan Pasar Pangururan, Kecamatan Pangururan Kabupaten Samosir – Sumatera Utara	2.62386409	98.69718045	\N
181	7	177	RESORT TOBA JULU/ LUMBAN RANG	Resort	Komp. GKPI Lumban Rang, Desa Sionggang Utara – Kecamatan Lumban Julu – Kabupaten Tobasa – Sumatera Utara	2.59642267	99.02404010	\N
182	7	178	RESORT LINTONG NI HUTA	Resort	GKPI Lintong ni Huta,Di Lintong ni huta,HUMBAHAS 22475	2.59643335	98.76228334	\N
183	7	179	Resort Doloksanggul II	Resort	Desa Silagala	2.26397793	98.74263587	\N
184	8	180	RESORT  PALEMBANG  I	Resort	Jl. Residen H.Abdul Rozak No.35  Palembang	-2.94605582	104.77733727	\N
185	8	181	RESORT  PALEMBANG II – Nazareth	Resort	Jl. Sanjaya Rt.033/Rw.011 Sukarame Palembang,	-2.91674014	104.70300790	\N
186	8	182	JEMAAT KHUSUS  JAMBI KOTA	Jemaat Khusus	Jl. Abd. Rahman Saleh No 9, Palmerah Lama, Jambi, 36139	-1.62843434	103.63410673	\N
187	8	183	RESORT  BENGKULU	Resort	Jl. Merapi Ujung 24, Rt.25/Rw.9 Kel. Panorama, Bengkulu 38226	-3.80518489	102.29351987	\N
188	8	184	RESORT BUKIT SION  MUARA BUNGO	Resort	Muara Bungo Lorong Sion Rt.34/RW.06  Kel. Pasir Putih Kec. Rimbo Tengah - Muara	-1.50529820	102.10556727	\N
189	8	185	RESORT  BANDAR LAMPUNG	Resort	Jl.Turi Raya Rt.05 Lingk. II Tanjung Senang, Bandar Lampung 35153	-5.36350236	105.26836727	\N
190	8	186	RESORT  SUNGAI BAHAR JAMBI	Resort	Komp. GKPI Sungai Bahar, VII, Desa Bukit Subur, Kec. Bahar Selatan	-2.02733452	103.48947322	\N
191	8	187	RESORT JAMBI	Resort	Perumahan Bougenville Blok JG No. 4  Jambi 36139	-1.60590179	103.54027855	\N
192	8	188	RESORT (Persiapan) TANJUNG JABUNG BARAT	Resort	Lampisi – Jambi	-1.31480838	102.94468910	\N
193	8	189	RESORT MUSI BANYU  ASIN	Resort	PO Box 14 – Sungai Lilin, Muba – Sumsel 30755	-2.52682491	104.10247701	\N
194	8	190	RESORT  MERANGIN	Resort	Jln. Lintas Sumatera KM3, Belakang RM Kawan Lamo, Kec. Bangko. Kab. Merangin - Jambi	-1.97118913	102.37760484	\N
195	8	191	JEMAAT KHUSUS KETAHUN	Jemaat Khusus	Jl. Anggrek RT.03, RW. 04 Kethun D1, Kec. Ketahun, Kab. Bengkulu Utara	-2.67266935	101.74055309	\N
196	8	\N	RESORT TANJUNG JABUNG INDAH	Resort	Pandan Makmur, Geragai, Kabupaten Tanjung Jabung Timur, Jambi 36764	-1.20269638	103.69350982	\N
197	8	192	JEMAAT KHUSUS KOTA BARU JAMBI	Jemaat Khusus	Paal Lima, Kota Baru, Paal Lima, Kec. Kota Baru, Kota Jambi, Jambi 36129	-1.63364591	103.60831846	\N
198	8	193	RESORT EKLESIA TANJUNG LEBAR	Resort	Perumahan 3 Inti PTP Nusantara VI Tanjung Lebar, Kec. Bahar Selatan, Kab. Muaro Jambi, 36365.	-2.01151029	103.56000676	\N
199	8	194	RESORT  MANDIANGIN	Resort	Jl. Jernang Baru, Bulian Baru, Batin XXIV, Kabupaten Batang Hari, Jambi 36656	-1.94558685	103.17287363	\N
200	8	195	RESORT  MUSI RAWAS	Resort	Komp. GKPI Tri karya – Desa Tri Karya – Kec. Purwodadi – Kab. Musi Rawas - 31668	-3.27304536	102.92606217	\N
201	8	196	GKPI  RESORT  LINTANG BUKIT BARISAN – Singkut II	Resort	Jl. Siliwangi, Singkut II, Ds.Siliwangi, Kec.Singkut, 37382	-2.53403399	102.66176500	\N
202	8	197	JEMAAT KHUSUS SEI PELAKAR	Jemaat Khusus	Jln. Lintas Sumatera, Kompleks BTN Merangin Raya Blok Mma No.2, Bangko, Kab.Merangin, Propinsi Jambi 37351	-1.62578933	103.63504151	\N
203	9	198	JEMAAT KHUSUS  DUMAI KOTA	Jemaat Khusus	Jl. Jend.Sudirman No. 307, Dumai, 22813	1.66242025	101.44562530	\N
204	9	199	RESORT  DURI  I  – SEBANGA	Resort	Jl. Jeruk Manis, Komplex GKPI Sebanga Duri, Riau, 28884	1.27412995	101.22310475	\N
205	9	200	RESORT  DURI  II – Babusalam	Resort	Jl. Karya  Bakti/Babusalam, Komp.GKPI  Air Jamban-Duri-Riau	1.29964579	101.18605314	\N
206	9	201	RESORT  BAGAN BATU	Resort	Jl. Pierre Tandean No.100 Bagan Batu, 28992-Riau	1.74437627	100.40461182	\N
207	9	202	RESORT  KANDIS	Resort	Jl.Raya Lintas P.Baru–Duri Km.81 Komp GKPI Kandis, Kab. Siak – Riau	0.95807022	101.24916251	\N
208	9	203	JEMAAT KHUSUS MARANATHA DURI	Jemaat Khusus	Jl. Rokan No. D No. 05  Duri – Riau, 28884	1.29232955	101.19409471	\N
209	9	204	RESORT DUMAI PANGKALAN SESAI	Resort	Jl. Dock Yard, Gg. Sakura No 03,  P.Sesai, Dumai – Riau	1.66779124	101.42016784	\N
210	9	205	RESORT ROKAN HILIR	Resort	Komp GKPI, Jl. Utama Bagansiapiapi – RIAU	1.70532030	100.65742660	\N
211	9	206	RESORT  Flamboyan – Kandis	Resort	Komp.GKPI Flamboyan, Desa Gading Sari  Kec.Tapung,Kab.Kampar - Riau,28464	0.95798545	101.24931202	\N
212	9	207	RESORT  PEKAN BARU KOTA	Resort	Jl. Palapa No. 4  Labuh Baru, Pekan Baru – Riau	0.51798432	101.42883670	\N
213	9	208	RESORT  RUMBAI	Resort	Jl. Berdikari Ujung No. 98, Komplex GKPI, Rumbai – Riau,	0.56118761	101.42551710	\N
214	9	209	JEMAAT KHUSUS PANGKALAN KERINCI	Jemaat Khusus	d/a. Loket Bus PMH Jalan Lintas Timur, Pkln.Kerinci–Riau	0.41115313	101.85545117	\N
215	9	210	RESORT  AGAPE Km 5 PANGKALAN KERINCI	Resort	Komp GKPI Agape,  Jln. Langgam II Km 5 Pangkalan Kerinci	0.38714250	101.81958350	\N
216	9	211	RESORT  LUBUK DALAM	Resort	Kecamatan Lubuk Dalam – Kabupaten Siak - Riau	0.60392605	101.79973520	\N
217	9	212	RESORT TUALANG PERAWANG	Resort	Jl.Ferri Km. 3, Desa Pinang Sebatang, Kec. Perawang, Kab.Siak, Riau	0.56787378	101.46537364	\N
218	9	213	JEMAAT  KHUSUS MINAS	Resort	. Hang Lekir, Kompleks GKPI Kel.Minas Jaya Minas-Riau-28000	0.83427205	101.35139049	\N
219	9	214	RESORT LINTAS TIMUR	Resort	GKPI Ukui, Jln. Lintas Timur  Ukui, Riau	0.09476057	102.12129799	\N
220	9	215	RESORT PALAS PEKAN BARU	Resort	GKPI Palas, Jl. Damai Rt.003 Rw.002, Kel. Palas, Kec. Rumbai, Pekanbaru 28264	0.84352598	101.44807094	\N
221	9	216	RESORT LABUH BARU BARAT PEKANBARU	Resort	d/a SMT Pakpahan, Jl. Garuda No. 5 Sigunggung, Labuh Barat – Pekanbaru	0.54761908	101.46478138	\N
222	9	\N	RESORT BALAM	Resort	Km.26 Rokan Hilir – Riau	2.05178411	100.66575284	\N
223	9	217	RESORT  INDRAGIRI	Resort	PO.Box 06, Pasir Penyu, Air Molek  INHU – RIAU	1.25611641	99.78812782	\N
224	9	218	RESORT DURI III	Resort	JL.Firma Toba II Kel.Titian Antui Kec. pinggir, Kab.Bengkalis-Riau	1.24972399	101.24248905	\N
225	9	219	JEMAAT KHUSUS SIMPANG BENAR	Jemaat Khusus	JL.Simpang benar Gg.Kemenyan Kel.Cempedak Rahuk-Kec.Tanah Putih.Rokan Hilir-Riau-28983	1.62685000	100.98456400	\N
226	9	220	RESORT ROKAN HULU	Resort	JL. Transmigrasi Tambusai Tengah Km.5 Murini Dalu Dalu Riau Tlk. Sono, Kec. Bonai Darussalam, Kabupaten Rokan Hulu, Riau	1.01435662	100.80751357	\N
227	10	221	JEMAAT KHUSUS  LETARE BENGKONG PALAPA  II	Jemaat Khusus	Komp GKPI, Bengkong Palapa II, Batam 29432	1.15882239	104.03069797	\N
228	10	222	JEMAAT KHUSUS TANJUNG PIAYU	Jemaat Khusus	Komp.GKPI, Perumnas GMP Tanjung Piayu, Batam	1.02845652	104.05795954	\N
229	10	223	JEMAAT KHUSUS BATU AJI	Jemaat Khusus	Komp. GKPI, Jl. Sekolah No. 1  Batu Aji Lama – Batam 29422	1.03816031	103.96632067	\N
230	10	224	RESORT  BATAM	Resort	Kav.Batuaji Baru Blok C7 No117 Sei Langkai-Sagulung-	1.03710887	103.99963253	\N
231	10	225	JEMAAT KHUSUS SEKUPANG	Jemaat Khusus	Perum Pondok Awal Blok. A. No. 22, Kel. Sei Harapan Sekupang, Batam	1.11812694	103.95634580	\N
232	10	226	RESORT  OKULI BATAM	Resort	082276656788	1.06485716	104.11364272	\N
233	10	227	JEMAAT KHUSUS BATU AJI BARU	Jemaat Khusus	Kav.Batuaji Baru Blok C7 No.117 Sei Langkai-sagulung-BATAM	1.03795252	103.96634243	\N
234	10	228	JEMAAT KHUSUS TANJUNG UBAN	Jemaat Khusus	Jl. Tj. Permai, Tj. Uban Sel., Kec. Bintan Utara, Kabupaten Bintan, Kepulauan Riau	1.05104756	104.24067350	\N
235	10	229	JEMAAT KHUSUS BUKIT SION BATAM - BATAM	Jemaat Khusus	Perumahan Bukit Kemuning Estate Blok F2 No.15 RT/RW 006/016 Kel. Mangsang  Kec. Sei Beduk, Kota Batam, Kepulauan Riau	1.05104756	104.06072228	\N
236	10	230	JEMAAT KHUSUS DAPUR 12	Jemaat Khusus	Kavling Seroja Blok D1, No. 82-84 Dapur 12 Batu Aji, Sungai Pelunggut, Kec. Sagulung, Kota Batam, Kepulauan Riau 29472	1.02724343	103.95182395	\N
237	10	231	Resort Simpang badak	Resort	Mahato, Kec. Tambusai Utara, Kabupaten Rokan Hulu, Riau 28558	1.37042248	100.28072704	\N
238	11	232	RESORT  JAKARTA RAYA I  (JAYA I) – Jelambar	Resort	Jl. Anyar I No 41 Wijaya Kusuma Jelambar, Jakarta Barat 11460	-6.15945699	106.77939527	\N
239	11	233	RESORT  JAKARTA RAYA II  (JAYA II) – Menteng	Resort	Jl. Cikini V  No. 5, Jakarta Pusat	-6.18893732	106.83670897	\N
240	11	234	JEMAAT KHUSUS SATRIA GROGOL – Jl.Satria Raya Grogol	Jemaat Khusus	Jl. Satria Raya No. 163, Grogol, Jakarta Barat, 11460	-6.16351423	106.78892682	\N
241	11	235	JEMAAT  KHUSUS RAWAMANGUN	Resort	Jl.Belanak VI No.28-B Rawamangun, Jakarta Timur 13220;	-6.19376134	106.89087789	\N
242	11	236	RESORT  BEKASI	Resort	Jl.Gunung Gede Raya No.1 Perumnas II Bekasi 17144	-6.22731936	106.98928207	\N
243	11	237	JEMAAT KHUSUS MARANATHA, CENGKARENG JAKARTA	Jemaat Khusus	Gg.Brohim, Kp.Utan No.59 Rt.010/04 Cengkareng Timur, Jakarta 11730	-6.14673845	106.73625871	\N
244	11	238	JEMAAT KHUSUS BOGOR	Jemaat Khusus	Jl. Sejahtera No.17 Keduk Badak Baru, Bogor, Jabar	-6.58541968	106.79633341	\N
245	11	239	RESORT JAKARTA RAYA  IV   (JAYA  IV)	Resort	Komp GKPI Pulo Mas, Jln. Mahoni Raya No. 33a, Pulo Mas, Kel. Kayu Putih, JAKTIM	-6.18244883	106.88011727	\N
246	11	240	JEMAAT  KHUSUS  RAWA LUMBU	Resort	Rawalumbu, Bekasi – Jawa Barat	-6.30113859	106.99418660	\N
247	11	241	Jemaat Khusus (Persiapan) CIKARANG	Jemaat Khusus	Jln. Rusa 10E No. 5, Perum Cikarang Baru – Kota Jababeka, Kab. Bekasi – Jabar	-6.32897324	107.14975877	\N
248	11	242	JEMAAT KHUSUS BANDUNG	Jemaat Khusus	Jl. Ciliwung No. 20, Bandung, 40114,	-6.85842383	107.62159729	\N
249	11	243	JEMAAT  KHUSUS CIMAHI	Resort	Bumi Prima Blok R No.21, Cimahi JABAR 40524	-6.80081912	107.53709791	\N
250	11	244	RESORT DIY–JAWA TENGAH  –  Yogyakarta	Resort	Jl.Magelang Km.4,5 Rogoyudan,Sinduadi Mlati Sleman,Yogyakarta 55284	-7.76775321	110.36093398	\N
251	11	245	RESORT  KALIMANTAN TIMUR – Balik Papan	Resort	Jl.BontoBulaeng No.47–49 Kel. Sumber Rejo, Balikpapan–Kaltim 76124	-1.22672457	116.85845417	\N
252	11	246	JEMAAT KHUSUS (Persiapan) BIMA INDAH CIREBON	Jemaat Khusus	Indah Estate Jl. Arjuna No. 6 RT/RW: 002/011 Kel. Sunyaragi, Kec. Kesambi Cirebon	-6.74138794	108.55454000	\N
253	11	247	JEMAAT KHUSUS BANDUNG BARAT	Jemaat Khusus	Jl. Halteau Selatan No.289/77 Rt.05/Rw.03 Bandung, 40183	-6.90062291	107.62719896	\N
254	11	248	RESORT (Persiapan) JAWA TIMUR –  Surabaya	Resort	Jl. Perum Ketintang Permai Blok AC No. 15  Surabaya	-7.30586372	112.70455867	\N
255	11	249	RESORT  KUTAI  TIMUR	Resort	Komp. GKPI Bontang, Jln. Surabaya No. 18 Kel. Gunung Telihan Kec. Bontang Barat 75332,	0.53002454	117.53014208	\N
256	11	250	RESORT  PADALARANG	Resort	JL. Padalarang Gg.Raden Saleh No. 38 RT03/15-Padalarang-Kab. Bandung Barat-Kp.40553.	-6.84395378	107.48957697	\N
257	11	251	RESORT (Persiapan) IMMANUEL BANDUNG	Resort	Jl. Muara Raya No.23 RT.05/RW.005 Kel. Pelindung Hewan	-6.91073567	107.71899029	\N
258	11	252	RESORT TANGERANG – BANTEN	Resort	Jln. Pawon Raya, Perumahan Taman Borobudur 2, Jln. Wijaya Blog GG No. 06 Perumnas Karawaci	-6.20639052	106.60528175	\N
259	11	253	JEMAAT KHUSUS (Persiapan) KARANG BAHAGIA – CIKARANG	Jemaat Khusus	Jl. KH. Dewantara No.16 Desa Sukaraya Kec.Karang Bahagia – Kab. Bekasi – Jawa Barat	-6.23273058	107.15855417	\N
260	11	254	JEMAAT KHUSUS EBEN HAEZAR – BONTANG	Jemaat Khusus	Jl. Surabaya I No.24 RT.19 Kelurahan Telihan Kec. Bontang Barat – Kota Bontang – Kalimantan Timur, 75388	0.13297460	117.45256624	\N
261	11	255	RESORT Tambun - BKU	Resort	Jl. Mawar X No.100 RT. 001/ RW. 003 Desa Tridaya sakti Kec. Tambun Selatan Kab. Bekasi, Jawa Barat.	-6.24618225	107.07452685	\N
262	11	256	JEMAAT KHUSUS (Pers) EBEN EZER BANJAR MASIN	Jemaat Khusus	jl. Ahmad Yani KM 10.2 Komplek Green Yani, Jalur II No 206 Kertak Hanyar Kab, Banjar, Kalimantan Selatan	-3.38234500	114.64247400	\N
263	11	\N	JEMAAT KHUSUS (Pers) MANUNGGAL BOGOR	Jemaat Khusus	GKPI JK ( pers ) Manunggal Bogor, Jl. Kp. Cincau No.21, RT.01/RW.11, Gudang, Kec. Bogor Sel., Kota Bogor, Jawa Barat 16123	-6.60803600	106.80076400	\N
264	11	257	JEMAAT KHUSUS DEPOK	Jemaat Khusus	JL Siliwangi Dalam No 29 Depok	-6.40036555	106.82371633	\N
265	11	258	JEMAAT KHUSUS CIPAYUNG	Jemaat Khusus	JL.Budi Murni Kec.Cipayung-Jakarta Timur	-6.33075826	106.89569380	\N
266	11	259	JEMAAT KHUSUS CITRA RAYA	Jemaat Khusus	Jl. Swadaya III, Ciakar, Kec. Panongan, Kabupaten Tangerang, Banten	-6.23195849	106.58882746	\N
53	3	53	JEMAAT KHUSUS SUKA PARDAMEAN	Jemaat Khusus	Jl. Farel Pasaribu No. 06, Pematangsiantar	2.94506392	99.06901813	Pematangsiantar
57	3	57	RESORT SIANTAR II – Siantar Sawah	Resort	Jl. Parapat Km. 2  Pematangsiantar	2.86887207	99.04725158	Pematangsiantar
59	3	59	Jemaat Khusus BUKIT SION – Martoba	Jemaat Khusus	Jl. Cemara No. 3, Pematangsiantar, 21147	2.84494635	99.15717595	Pematangsiantar
61	3	61	JEMAAT KHUSUS SIMPANG PANE	Jemaat Khusus	Jl. Saribudolok No. 361  Pematangsiantar  21161	2.93408000	99.01984524	Pematangsiantar
62	3	62	RESORT SIANTAR IV – Maranatha Perumnas Batu 6	Resort	Jl.Mahoni Raya Ujung Perumnas Batu 6, Pematangsiantar	2.97546078	99.12824444	Pematangsiantar
63	3	63	JEMAAT KHUSUS SIANTAR KOTA	Jemaat Khusus	Jl. Enggang No. 36  Pematangsiantar 21114	2.95882080	99.05682806	Pematangsiantar
64	3	64	JEMAAT KHUSUS TOMUAN	Jemaat Khusus	Jl.Narumonda Bawah  No.178 Pematangsiantar 21133	2.96307006	99.07382810	Pematangsiantar
65	3	65	JEMAAT KHUSUS IMMANUEL – Jalan Asahan	Jemaat Khusus	Komp GKPI, Jl. Sangnawaluh No. 40 Pematangsiantar 21151.	2.96889434	99.08584399	Pematangsiantar
66	3	66	RESORT SIANTAR VI – Desa Bane	Resort	Kompleks GKPI, Jl. Bintang Maratur No. 3, Pematangsiantar	2.97245246	99.05425525	Pematangsiantar
68	3	68	JEMAAT KHUSUS BONGBONGAN	Jemaat Khusus	Bombongan, Pematangsiantar,	2.99245007	99.08081690	Pematangsiantar
76	3	76	JEMAAT KHUSUS AEK NAULI	Jemaat Khusus	JL.D.I.Panjaitan 47 NH .PematangSiantar	2.96180983	99.05180970	Pematangsiantar
78	3	78	RESORT MARIHAT	Resort	JL.Bahkora II-Marihat 3,21128	2.93196738	99.06457889	Pematangsiantar
54	3	54	RESORT TANAH JAWA I – Tanah Jawa Kota	Resort	Jl. Gereja,  Komp  GKPI, Tanah Jawa, Simalungun 21181	2.88467715	99.18350111	Simalungun
55	3	55	RESORT LARAS – Perkebunan Laras	Resort	Komplex GKPI Laras, Pos Serbelawan  21155,	2.87266374	98.97353527	Simalungun
56	3	56	RESORT BAHAL GAJAH – Bahal Gajah	Resort	Komp GKPI Bahal Gajah, Pos Tiga Bolon, Simalungun	2.93416893	99.04725158	Simalungun
58	3	58	RESORT BALATA – Balata	Resort	Komp GKPI,  Balata – Simalungun  21172,	2.97169393	99.07220032	Simalungun
60	3	60	RESORT HATONDUHAN	Resort	Komp GKPI  Hatonduhan, Tanah Jawa  21182	2.84494635	99.15305608	Simalungun
67	3	67	RESORT PARDOMUAN	Resort	Jl. Seribu Dolok Janggir Leto No. 475, Kec.Panei,Kab.Simalungun,21161	2.92336857	99.00679350	Simalungun
75	3	75	RESORT JUBILATE	Resort	Jalan Asahan Km, 4 kecamatan Siantar kabupaten Simalungun	2.96806743	99.10684920	Simalungun
77	3	77	RESORT PANGANTARAN	Resort	Komp.GKPI Pangantaran-Tanah jawa-Kab.Simalungun	2.83573400	99.12055300	Simalungun
79	3	79	Resort Perdagangan	Resort	Jl. Gereja, Perdagangan I, Kec. Bandar, Kabupaten Simalungun, Sumatera Utara 21184	3.16111580	99.32783151	Simalungun
80	3	80	Jemaat Khusus Sorba	Jemaat Khusus	Ketetapan Tuhan tidak pernah berobah JAMITA TANGAL 17 MARET 2024, JUDIKA  NAST : JEREMIA 31 : 35-37	2.83448620	99.19874172	Simalungun
69	3	69	JEMAAT KHUSUS TEBING TINGGI	Jemaat Khusus	Jl. Sutomo, Komplex GKPI, Tebing Tinggi,  20632	3.32819670	99.16398162	Tebing Tinggi
71	3	71	RESORT TEBING TINGGI  II – Kota Damai	Resort	Jl. Sei Kelembah No. 25, Kel. Durian, Tebing Tinggi, 20621	3.32275113	99.14673516	Tebing Tinggi
70	3	70	RESORT SEI  RAMPAH	Resort	Komp GKPI, Samping Tanah Lapang, Sei Rampah 20625	3.47728632	99.14169150	Serdang Bedagai
72	3	72	RESORT KAMPUNG JUHAR	Resort	, Jl.Besar Bdr Khalipah, Komp.GKPI Kamp.Juhar, Kec.Bandar Kalifah, Kab Sergai	3.40581881	99.26296810	Serdang Bedagai
73	3	73	JEMAAT KHUSUS SEI BAMBAN	Jemaat Khusus	Dusun IX Panglong Desa Sei Bamban – Serdang Bedagai	3.49885273	99.18324472	Serdang Bedagai
74	3	74	RESORT IMMANUEL PABATU	Resort	di GKPI Pabatu Ds.Kedai Damar-Kec. Tebing Tinggi, Kab. Sergai	3.29220849	99.11316652	Serdang Bedagai
\.


--
-- Data for Name: wilayah_operasional; Type: TABLE DATA; Schema: wilayah; Owner: -
--

COPY wilayah.wilayah_operasional (id_wilayah, nama_wilayah, cakupan_area) FROM stdin;
1	Wilayah 1	Medan, Langkat, Binjai
2	Wilayah 2	Medan, Deli Serdang, Serdang Bedagai
3	Wilayah 3	Pematangsiantar, Simalungun, Tebing Tinggi
4	Wilayah 4	Dairi, Pakpak Barat, Karo, Aceh Tenggara
5	Wilayah 5	Asahan, Batubara, Tanjungbalai, Labuhanbatu
6	Wilayah 6	Tapanuli Utara, Tapanuli Selatan, Sibolga, Tapteng
7	Wilayah 7	Humbang Hasundutan, Samosir, Toba
8	Wilayah 8	Sumatera Selatan, Jambi, Bengkulu, Lampung
9	Wilayah 9	Riau (Dumai, Duri, Pekanbaru, Siak)
10	Wilayah 10	Kepulauan Riau (Batam, Bintan)
11	Wilayah 11	DKI Jakarta, Jawa Barat, DIY, Kaltim, Kalsel
\.


--
-- Name: kegiatan_pendampingan_id_kegiatan_seq; Type: SEQUENCE SET; Schema: gereja; Owner: -
--

SELECT pg_catalog.setval('gereja.kegiatan_pendampingan_id_kegiatan_seq', 13, true);


--
-- Name: pendeta_id_pendeta_seq; Type: SEQUENCE SET; Schema: gereja; Owner: -
--

SELECT pg_catalog.setval('gereja.pendeta_id_pendeta_seq', 1, false);


--
-- Name: kegiatan_pendampingan kegiatan_pendampingan_pkey; Type: CONSTRAINT; Schema: gereja; Owner: -
--

ALTER TABLE ONLY gereja.kegiatan_pendampingan
    ADD CONSTRAINT kegiatan_pendampingan_pkey PRIMARY KEY (id_kegiatan);


--
-- Name: pendeta pendeta_pkey; Type: CONSTRAINT; Schema: gereja; Owner: -
--

ALTER TABLE ONLY gereja.pendeta
    ADD CONSTRAINT pendeta_pkey PRIMARY KEY (id_pendeta);


--
-- Name: unit_gereja unit_gereja_pkey; Type: CONSTRAINT; Schema: gereja; Owner: -
--

ALTER TABLE ONLY gereja.unit_gereja
    ADD CONSTRAINT unit_gereja_pkey PRIMARY KEY (id_gereja);


--
-- Name: wilayah_operasional wilayah_operasional_pkey; Type: CONSTRAINT; Schema: wilayah; Owner: -
--

ALTER TABLE ONLY wilayah.wilayah_operasional
    ADD CONSTRAINT wilayah_operasional_pkey PRIMARY KEY (id_wilayah);


--
-- Name: idx_pendeta_nama; Type: INDEX; Schema: gereja; Owner: -
--

CREATE INDEX idx_pendeta_nama ON gereja.pendeta USING btree (nama_pendeta);


--
-- Name: idx_unit_gereja_kategori; Type: INDEX; Schema: gereja; Owner: -
--

CREATE INDEX idx_unit_gereja_kategori ON gereja.unit_gereja USING btree (kategori);


--
-- Name: idx_unit_gereja_nama; Type: INDEX; Schema: gereja; Owner: -
--

CREATE INDEX idx_unit_gereja_nama ON gereja.unit_gereja USING btree (nama_gereja);


--
-- Name: idx_unit_gereja_pendeta; Type: INDEX; Schema: gereja; Owner: -
--

CREATE INDEX idx_unit_gereja_pendeta ON gereja.unit_gereja USING btree (id_pendeta);


--
-- Name: idx_unit_gereja_wilayah; Type: INDEX; Schema: gereja; Owner: -
--

CREATE INDEX idx_unit_gereja_wilayah ON gereja.unit_gereja USING btree (id_wilayah);


--
-- Name: kegiatan_pendampingan kegiatan_pendampingan_id_gereja_fkey; Type: FK CONSTRAINT; Schema: gereja; Owner: -
--

ALTER TABLE ONLY gereja.kegiatan_pendampingan
    ADD CONSTRAINT kegiatan_pendampingan_id_gereja_fkey FOREIGN KEY (id_gereja) REFERENCES gereja.unit_gereja(id_gereja);


--
-- Name: unit_gereja unit_gereja_id_pendeta_fkey; Type: FK CONSTRAINT; Schema: gereja; Owner: -
--

ALTER TABLE ONLY gereja.unit_gereja
    ADD CONSTRAINT unit_gereja_id_pendeta_fkey FOREIGN KEY (id_pendeta) REFERENCES gereja.pendeta(id_pendeta);


--
-- Name: unit_gereja unit_gereja_id_wilayah_fkey; Type: FK CONSTRAINT; Schema: gereja; Owner: -
--

ALTER TABLE ONLY gereja.unit_gereja
    ADD CONSTRAINT unit_gereja_id_wilayah_fkey FOREIGN KEY (id_wilayah) REFERENCES wilayah.wilayah_operasional(id_wilayah);


--
-- PostgreSQL database dump complete
--

\unrestrict mzrNBeDDIoswVaNL2GFYhGEUiVcDGhQBNLKEsi02OetNxJVDTrwwJpAmVJiXCil

