-- PROJE 15: SPOR SALONU ÜYELİK SİSTEMİ
-- =================================================================
-- UTF-8. Temiz proje şemasında F5 ile bir kez çalıştırın.
-- DDL örtük COMMIT yapar. Mevcut tabloları silmez.
-- =================================================================
-- Grup Üyeleri:
-- 221002083 - Arif Yarencik
-- 231001062 - Yiğit Yavuz Tok
-- 241001405 - Zeynep Koz
-- =================================================================

SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
SET SQLBLANKLINES ON

-- =================================================================
-- 1. TABLOLAR VE FOREIGN KEY
-- =================================================================

-- ÜYE 1 221002083 - Arif Yarencik
-- Üyelik paketlerini, hazırlayan kişiyi ve yılı saklıyoruz. Aynı paket adı ve yıl tekrar edemez.
CREATE TABLE P15_T1 (
    P15_T1_ID NUMBER,
    TITLE     VARCHAR2(150) NOT NULL,
    AUTHOR    VARCHAR2(100) NOT NULL,
    YEAR      NUMBER(4)     NOT NULL,
    CONSTRAINT PK_P15_T1 PRIMARY KEY (P15_T1_ID),
    CONSTRAINT CK_P15_T1_YEAR CHECK (YEAR BETWEEN 2000 AND 2100),
    CONSTRAINT UQ_P15_T1_TITLE_YEAR UNIQUE (TITLE, YEAR)
);

-- Üyelerin ad, soyad ve e-posta bilgilerini tutuyoruz. E-posta adresi benzersiz olmalı.
CREATE TABLE P15_T5 (
    P15_T5_ID  NUMBER,
    FIRST_NAME VARCHAR2(50)  NOT NULL,
    LAST_NAME  VARCHAR2(50)  NOT NULL,
    EMAIL      VARCHAR2(100) NOT NULL,
    CONSTRAINT PK_P15_T5 PRIMARY KEY (P15_T5_ID),
    CONSTRAINT UQ_P15_T5_EMAIL UNIQUE (EMAIL)
);

-- Üyelik ve kampanya kodlarını açıklamalarıyla saklıyoruz. Her kod benzersiz olmalı.
CREATE TABLE P15_T6 (
    P15_T6_ID   NUMBER,
    CODE        VARCHAR2(30)  NOT NULL,
    DESCRIPTION VARCHAR2(200) NOT NULL,
    CONSTRAINT PK_P15_T6 PRIMARY KEY (P15_T6_ID),
    CONSTRAINT UQ_P15_T6_CODE UNIQUE (CODE)
);

-- ÜYE 2 231001062 - Yiğit Yavuz Tok
-- Ödeme tutarını, durumunu ve tarihini tutuyoruz. Negatif tutara izin vermiyoruz.
CREATE TABLE P15_T2 (
    P15_T2_ID NUMBER,
    AMOUNT    NUMBER(12,2) CONSTRAINT P15_T2_AMOUNT_NN NOT NULL,
    STATUS    VARCHAR2(20) CONSTRAINT P15_T2_STATUS_NN NOT NULL,
    "DATE"    DATE         CONSTRAINT P15_T2_DATE_NN NOT NULL,
    CONSTRAINT P15_T2_PK PRIMARY KEY (P15_T2_ID),
    CONSTRAINT P15_T2_AMOUNT_CK CHECK (AMOUNT >= 0),
    CONSTRAINT P15_T2_STATUS_CK
        CHECK (STATUS IN ('PAID', 'PENDING', 'CANCELLED'))
);

-- Ödeme detaylarını saklıyoruz. REF_ID ile P15_T2 tablosundaki ilgili ödemeye bağlanıyoruz.
CREATE TABLE P15_T3 (
    P15_T3_ID NUMBER,
    REF_ID    NUMBER       CONSTRAINT P15_T3_REF_ID_NN NOT NULL,
    QTY       NUMBER       CONSTRAINT P15_T3_QTY_NN NOT NULL,
    PRICE     NUMBER(12,2) CONSTRAINT P15_T3_PRICE_NN NOT NULL,
    CONSTRAINT P15_T3_PK PRIMARY KEY (P15_T3_ID),
    CONSTRAINT P15_T3_T2_FK FOREIGN KEY (REF_ID)
        REFERENCES P15_T2 (P15_T2_ID),
    CONSTRAINT P15_T3_QTY_CK CHECK (QTY > 0 AND QTY = TRUNC(QTY)),
    CONSTRAINT P15_T3_PRICE_CK CHECK (PRICE >= 0)
);

-- Antrenör adlarını ve kayıt tarihlerini tutuyoruz.
CREATE TABLE P15_T4 (
    P15_T4_ID    NUMBER,
    NAME         VARCHAR2(100) CONSTRAINT P15_T4_NAME_NN NOT NULL,
    CREATED_DATE DATE          CONSTRAINT P15_T4_CREATED_DATE_NN NOT NULL,
    CONSTRAINT P15_T4_PK PRIMARY KEY (P15_T4_ID)
);

-- ÜYE 3 241001405 - Zeynep Koz
-- Antrenman programının adını, hazırlayan kişiyi ve yılını saklıyoruz.
CREATE TABLE P15_T7 (
    P15_T7_ID NUMBER,
    TITLE VARCHAR2(150) NOT NULL,
    AUTHOR VARCHAR2(100) NOT NULL,
    YEAR NUMBER(4) NOT NULL,

    CONSTRAINT PK_P15_T7
        PRIMARY KEY (P15_T7_ID),

    CONSTRAINT CHK_P15_T7_YEAR
        CHECK (YEAR BETWEEN 1900 AND 2100)
);

-- Ödeme kayıtlarını tutuyoruz. Tutar negatif olamaz ve durum üç geçerli değerden biri olmalı.
CREATE TABLE P15_T8 (
    P15_T8_ID NUMBER,
    AMOUNT NUMBER(12,2) NOT NULL,
    STATUS VARCHAR2(20) NOT NULL,
    "DATE" DATE NOT NULL,

    CONSTRAINT PK_P15_T8
        PRIMARY KEY (P15_T8_ID),

    CONSTRAINT CHK_P15_T8_AMOUNT
        CHECK (AMOUNT >= 0),

    CONSTRAINT CHK_P15_T8_STATUS
        CHECK (STATUS IN ('PAID', 'PENDING', 'CANCELLED'))
);

-- =================================================================
-- 2. ÖRNEK VERİLER VE SEQUENCE
-- =================================================================

-- ÜYE 1 221002083 - Arif Yarencik
-- Üyelik paketleri, üye bilgileri ve kampanya kodları için örnek kayıtlar.
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (1, 'Aylik Standart Uyelik Paketi', 'Salon Yonetimi', 2025);
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (2, '3 Aylik Fitnes Paket', 'Emre Kaya', 2025);
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (3, '6 Aylik Premium Uyelik', 'Selin Demir', 2025);
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (4, 'Yillik VIP Spor Uyelik', 'Mert Yilmaz', 2026);
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (5, 'Ogrenci Aylik Uyelik Plani', 'Ayse Sahin', 2026);
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (6, 'Kadinlara Ozel Reformer Pilates', 'Deniz Arslan', 2026);
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (7, 'Birebir Kisisel Antrenman 10 Seans', 'Burak Celik', 2026);
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (8, 'Hafta Sonu Kardiyo ve Grup Dersleri', 'Zeynep Aydin', 2026);
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (9, 'Sabah 06:00-12:00 Erken Kus Uyelik', 'Hakan Koc', 2026);
INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR) VALUES (10, 'Kadin Uyelik ve Grup Egzersiz Paketi', 'Elif Kurt', 2026);
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (1, 'Ahmet', 'Yilmaz', 'ahmet.yilmaz@sporsalonu.com');
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (2, 'Elif', 'Demir', 'elif.demir@sporsalonu.com');
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (3, 'Can', 'Ozturk', 'can.ozturk@sporsalonu.com');
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (4, 'Merve', 'Kaya', 'merve.kaya@sporsalonu.com');
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (5, 'Burak', 'Sahin', 'burak.sahin@sporsalonu.com');
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (6, 'Sude', 'Celik', 'sude.celik@sporsalonu.com');
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (7, 'Emre', 'Aydin', 'emre.aydin@sporsalonu.com');
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (8, 'Zeynep', 'Koc', 'zeynep.koc@sporsalonu.com');
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (9, 'Kaan', 'Arslan', 'kaan.arslan@sporsalonu.com');
INSERT INTO P15_T5 (P15_T5_ID, FIRST_NAME, LAST_NAME, EMAIL) VALUES (10, 'Irem', 'Kurt', 'irem.kurt@sporsalonu.com');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (1, 'AYLIK1M', 'Standart 1 aylik salon uyelik kodu');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (2, 'PAKET3M', '3 aylik abonelik plan kodu');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (3, 'PAKET6M', '6 aylik abonelik plan kodu');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (4, 'VIP12M', '12 aylik VIP uyelik kodu');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (5, 'OGR20', 'Ogrenci uyelik indirim kodu');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (6, 'PT10', '10 seans ozel antrenor kodu');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (7, 'PILATES8', '8 derslik pilates paket kodu');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (8, 'KARDIO5', 'Kardiyo ve grup dersi kodu');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (9, 'SABAH15', 'Sabah seansi uyelik kodu');
INSERT INTO P15_T6 (P15_T6_ID, CODE, DESCRIPTION) VALUES (10, 'ARKADAS25', 'Arkadas davet kampanya kodu');

-- ÜYE 2 231001062 - Yiğit Yavuz Tok
-- Ödeme, ödeme detayı ve antrenör kayıtları. Önce ödemeleri ekliyoruz çünkü detaylar bunlara bağlı.
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (1, 1200, 'PAID',      DATE '2026-01-05');
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (2, 1500, 'PAID',      DATE '2026-01-08');
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (3, 3000, 'PENDING',   DATE '2026-01-10');
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (4, 4500, 'PAID',      DATE '2026-02-01');
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (5,  800, 'CANCELLED', DATE '2026-02-05');
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (6, 2400, 'PENDING',   DATE '2026-02-12');
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (7, 6000, 'PAID',      DATE '2026-03-01');
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (8, 1800, 'PAID',      DATE '2026-03-06');
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (9, 3600, 'PENDING',   DATE '2026-03-10');
INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE") VALUES (10, 900, 'CANCELLED', DATE '2026-03-15');
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (1,   1, 1, 1200);
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (2,   2, 1, 1500);
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (3,   3, 3, 1000);
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (4,   4, 3, 1500);
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (5,   5, 1,  800);
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (6,   6, 2, 1200);
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (7,   7, 6, 1000);
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (8,   8, 2,  900);
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (9,   9, 3, 1200);
INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE) VALUES (10, 10, 1,  900);
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (1,  'Antrenör Deniz (Örnek)', DATE '2025-09-01');
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (2,  'Antrenör Ekin (Örnek)',  DATE '2025-09-05');
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (3,  'Antrenör Duru (Örnek)',  DATE '2025-09-12');
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (4,  'Antrenör Arda (Örnek)',  DATE '2025-10-01');
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (5,  'Antrenör Ece (Örnek)',   DATE '2025-10-08');
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (6,  'Antrenör Bora (Örnek)',  DATE '2025-10-15');
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (7,  'Antrenör Ada (Örnek)',   DATE '2025-11-01');
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (8,  'Antrenör Doruk (Örnek)', DATE '2025-11-10');
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (9,  'Antrenör İdil (Örnek)',  DATE '2025-12-01');
INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE) VALUES (10, 'Antrenör Kuzey (Örnek)', DATE '2025-12-15');

-- ÜYE 3 241001405 - Zeynep Koz
-- Antrenman programları ve ödeme kayıtları.
INSERT INTO P15_T7 VALUES (1, 'Full Body', 'Ahmet Yılmaz', 2026);
INSERT INTO P15_T7 VALUES (2, 'Upper Body', 'Mehmet Kaya', 2026);
INSERT INTO P15_T7 VALUES (3, 'Lower Body', 'Elif Demir', 2026);
INSERT INTO P15_T7 VALUES (4, 'Kardiyo', 'Ayşe Çelik', 2025);
INSERT INTO P15_T7 VALUES (5, 'Pilates', 'Zeynep Aydın', 2026);
INSERT INTO P15_T7 VALUES (6, 'Yoga', 'Deniz Şahin', 2025);
INSERT INTO P15_T7 VALUES (7, 'HIIT', 'Can Arslan', 2026);
INSERT INTO P15_T7 VALUES (8, 'CrossFit', 'Emre Koç', 2025);
INSERT INTO P15_T7 VALUES (9, 'Güç Antrenmanı', 'Burcu Özkan', 2026);
INSERT INTO P15_T7 VALUES (10, 'Esneme Programı', 'Selin Yıldız', 2026);
INSERT INTO P15_T8 VALUES (1, 750, 'PAID', DATE '2026-12-01');
INSERT INTO P15_T8 VALUES (2, 1500, 'PAID', DATE '2026-12-02');
INSERT INTO P15_T8 VALUES (3, 2500, 'PENDING', DATE '2026-12-03');
INSERT INTO P15_T8 VALUES (4, 750, 'CANCELLED', DATE '2026-12-04');
INSERT INTO P15_T8 VALUES (5, 3000, 'PAID', DATE '2026-12-05');
INSERT INTO P15_T8 VALUES (6, 1200, 'PENDING', DATE '2026-12-06');
INSERT INTO P15_T8 VALUES (7, 900, 'PAID', DATE '2026-12-07');
INSERT INTO P15_T8 VALUES (8, 4500, 'PAID', DATE '2026-12-08');
INSERT INTO P15_T8 VALUES (9, 1800, 'CANCELLED', DATE '2026-12-09');
INSERT INTO P15_T8 VALUES (10, 6000, 'PAID', DATE '2026-12-10');
COMMIT;

-- ÜYE 1 221002083 - Arif Yarencik
-- İlk 10 ID örnek verilerde kullanıldığı için yeni numaraları 11’den başlatıyoruz.
CREATE SEQUENCE SEQ_P15_T1 START WITH 11 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_P15_T5 START WITH 11 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_P15_T6 START WITH 11 INCREMENT BY 1 NOCACHE NOCYCLE;

-- =================================================================
-- 3. PROSEDÜRLER
-- =================================================================

-- ÜYE 1 221002083 - Arif Yarencik
-- Yeni üyelik paketi ekler. Aynı ad ve yıl varsa eklemeyi engeller; ID için sequence kullanır.
CREATE OR REPLACE PROCEDURE prc_P15_add_main (
    p_title  IN P15_T1.TITLE%TYPE,
    p_author IN P15_T1.AUTHOR%TYPE,
    p_year   IN P15_T1.YEAR%TYPE
) IS
    v_cnt      NUMBER := 0;
    v_new_id   NUMBER;
    ex_P15_dup EXCEPTION;
BEGIN
    SELECT COUNT(*)
      INTO v_cnt
      FROM P15_T1
     WHERE UPPER(TRIM(TITLE)) = UPPER(TRIM(p_title))
       AND YEAR = p_year;

    IF v_cnt > 0 THEN
        RAISE ex_P15_dup;
    END IF;

    v_new_id := SEQ_P15_T1.NEXTVAL;

    INSERT INTO P15_T1 (P15_T1_ID, TITLE, AUTHOR, YEAR)
    VALUES (v_new_id, p_title, p_author, p_year);

    -- Transaction kontrolü çağıran oturuma bırakılır.
    -- COMMIT yapmıyoruz; çağıran kişi gerekirse işlemi geri alabilsin.
    DBMS_OUTPUT.PUT_LINE('BASARILI: P15_T1 kaydi eklendi. ID = ' || v_new_id);
EXCEPTION
    WHEN ex_P15_dup THEN
        DBMS_OUTPUT.PUT_LINE('HATA (ex_P15_dup): "' || p_title || '" (' || p_year || ') kaydi zaten mevcut.');
        RAISE_APPLICATION_ERROR(-20011, 'Mukerrer kayit engellendi (ex_P15_dup).');
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('HATA (DUP_VAL_ON_INDEX): Unique kisit ihlali olustu.');
        RAISE_APPLICATION_ERROR(-20012, 'Unique index ihlali (DUP_VAL_ON_INDEX).');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('BEKLENMEYEN HATA: ' || SQLERRM);
        RAISE;
END prc_P15_add_main;
/

-- ÜYE 2 231001062 - Yiğit Yavuz Tok
-- Mevcut ödemenin tutarını, durumunu ve tarihini günceller. Önce girilen bilgileri kontrol eder.
CREATE OR REPLACE PROCEDURE prc_P15_add_aux (
    p_payment_id   IN NUMBER,
    p_amount       IN NUMBER,
    p_status       IN VARCHAR2,
    p_payment_date IN VARCHAR2
) IS
    ex_P15_invalid EXCEPTION;
    l_payment_date P15_T2."DATE"%TYPE;
BEGIN
    IF p_payment_id IS NULL OR p_payment_id <= 0
       OR p_payment_id <> TRUNC(p_payment_id) THEN
        RAISE_APPLICATION_ERROR(-20101, 'Ödeme ID pozitif bir tam sayı olmalıdır.');
    END IF;

    -- NUMBER(12,2) en çok 10 tam sayı basamağı saklayabilir.
    IF p_amount IS NULL OR p_amount < 0 OR p_amount > 9999999999.99 THEN
        RAISE_APPLICATION_ERROR(-20102,
            'Ödeme tutarı NULL olamaz; 0 ile 9999999999.99 arasında olmalıdır.');
    END IF;

    IF p_status IS NULL OR p_status NOT IN ('PAID', 'PENDING', 'CANCELLED') THEN
        RAISE_APPLICATION_ERROR(-20103,
            'Ödeme durumu PAID, PENDING veya CANCELLED olmalıdır.');
    END IF;

    -- Tarihi YYYY-MM-DD biçiminde ve boşluksuz kabul ediyoruz. FX ile takvimde geçerli olmasını da kontrol ediyoruz.
    IF p_payment_date IS NULL OR LENGTH(p_payment_date) <> 10
       OR NOT REGEXP_LIKE(p_payment_date, '^[0-9]{4}-[0-9]{2}-[0-9]{2}$', 'c') THEN
        RAISE ex_P15_invalid;
    END IF;

    BEGIN
        l_payment_date := TO_DATE(p_payment_date, 'FXYYYY-MM-DD');
    EXCEPTION
        WHEN OTHERS THEN
        
            -- Tarih dönüşüm hatalarını kendi exception mesajımıza çeviriyoruz.
            IF SQLCODE BETWEEN -1899 AND -1800 THEN
                RAISE ex_P15_invalid;
            END IF;
            RAISE;
    END;

    UPDATE P15_T2
       SET AMOUNT = p_amount,
           STATUS = p_status,
           "DATE" = l_payment_date
     WHERE P15_T2_ID = p_payment_id;

    -- UPDATE, bulunamayan kayıt için NO_DATA_FOUND üretmez.
    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20105, 'Güncellenecek ödeme kaydı bulunamadı.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Ödeme güncellendi. ID=' || p_payment_id
        || ', durum=' || p_status || ', tarih=' || p_payment_date);
EXCEPTION
    WHEN ex_P15_invalid THEN
        RAISE_APPLICATION_ERROR(-20104,
            'Geçersiz tarih: YYYY-MM-DD biçiminde, takvimde bulunan bir tarih girin.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE; -- Yukarıda açıklanan doğrulama hatasının kodunu korur.
        END IF;
        RAISE_APPLICATION_ERROR(-20199,
            'Ödeme güncellenirken beklenmeyen hata: ' || SUBSTR(SQLERRM, 1, 300), TRUE);
END prc_P15_add_aux;
/

-- ÜYE 3 241001405 - Zeynep Koz
-- Minimum tutara göre ödemeleri filtreler ve durum bazında toplamları raporlar.
CREATE OR REPLACE PROCEDURE prc_P15_add_process (
    p_limit IN NUMBER DEFAULT 0
)
AS
    v_paid NUMBER;
    v_pending NUMBER;
    v_cancelled NUMBER;
    v_count NUMBER;

    -- Geçersiz ödeme limiti içn kendi exception türümüzü belirledik
    ex_P15_neg EXCEPTION;

BEGIN
    -- Negatif veya gecersiz limit kontrolu
    IF p_limit IS NULL OR p_limit < 0 THEN
        RAISE ex_P15_neg;
    END IF;

    -- Tahsil edilen odemeler
    SELECT NVL(SUM(AMOUNT), 0)
    INTO v_paid
    FROM P15_T8
    WHERE STATUS = 'PAID'
    AND AMOUNT >= p_limit;

    -- Bekleyen odemeler
    SELECT NVL(SUM(AMOUNT), 0)
    INTO v_pending
    FROM P15_T8
    WHERE STATUS = 'PENDING'
    AND AMOUNT >= p_limit;

    -- Iptal edilen odemeler
    SELECT NVL(SUM(AMOUNT), 0)
    INTO v_cancelled
    FROM P15_T8
    WHERE STATUS = 'CANCELLED'
    AND AMOUNT >= p_limit;

    -- Toplam kayit sayisi
    SELECT COUNT(*)
    INTO v_count
    FROM P15_T8
    WHERE AMOUNT >= p_limit;

    DBMS_OUTPUT.PUT_LINE('--- ODEME RAPORU ---');
    DBMS_OUTPUT.PUT_LINE('Minimum tutar: ' || p_limit || ' TL');
    DBMS_OUTPUT.PUT_LINE('Tahsil edilen: ' || v_paid || ' TL');
    DBMS_OUTPUT.PUT_LINE('Bekleyen: ' || v_pending || ' TL');
    DBMS_OUTPUT.PUT_LINE('Iptal edilen: ' || v_cancelled || ' TL');
    DBMS_OUTPUT.PUT_LINE('Toplam kayit: ' || v_count);

EXCEPTION
    WHEN ex_P15_neg THEN
        RAISE_APPLICATION_ERROR(-20015,
            'Odeme limiti negatif veya bos olamaz.');
END;
/

-- =================================================================
-- 4. FONKSİYONLAR
-- =================================================================

-- ÜYE 1 221002083 - Arif Yarencik
-- Girilen yıla ait üyelik paketi sayısını döndürür. Kayıt yoksa uyarı verip 0 döndürür.
CREATE OR REPLACE FUNCTION fn_P15_get_count (
    p_year IN P15_T1.YEAR%TYPE
) RETURN NUMBER IS
    v_count NUMBER := 0;
BEGIN
    SELECT COUNT(*)
      INTO v_count
      FROM P15_T1
     WHERE YEAR = p_year;

    IF v_count = 0 THEN
        RAISE NO_DATA_FOUND;
    END IF;

    RETURN v_count;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('UYARI (NO_DATA_FOUND): ' || p_year || ' yili icin P15_T1 kaydi bulunamadi.');
        RETURN 0;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('FONKSIYON HATASI: ' || SQLERRM);
        RAISE;
END fn_P15_get_count;
/

-- ÜYE 2  231001062 - Yiğit Yavuz Tok
-- Ödemelerin toplamını hesaplar. Durum filtresi ve bölen ile farklı raporlar alınabilir.
CREATE OR REPLACE FUNCTION fn_P15_get_sum (
    p_status  IN VARCHAR2 DEFAULT NULL,
    p_divisor IN NUMBER DEFAULT 1
) RETURN NUMBER IS
    l_total NUMBER;
BEGIN
    -- NULL durum filtresi, tüm ödeme durumlarının dahil edilmesidir.
    IF p_status IS NOT NULL
       AND p_status NOT IN ('PAID', 'PENDING', 'CANCELLED') THEN
        RAISE_APPLICATION_ERROR(-20201, 'Toplam için geçersiz ödeme durumu.');
    END IF;

    IF p_divisor IS NULL OR p_divisor < 0 THEN
        RAISE_APPLICATION_ERROR(-20202,
            'Raporlama böleni NULL veya negatif olamaz.');
    END IF;

    SELECT NVL(SUM(AMOUNT), 0)
      INTO l_total
      FROM P15_T2
     WHERE p_status IS NULL OR STATUS = p_status;

    -- Sıfırı burada önceden reddetmiyoruz: gerçek bölme işlemi
    -- ZERO_DIVIDE üretir ve aşağıdaki handler tarafından yakalanır.
    -- Bölen 1: TL toplamı; bölen 1000: bin TL cinsinden toplam.
    RETURN l_total / p_divisor;
EXCEPTION
    WHEN ZERO_DIVIDE THEN
        RAISE_APPLICATION_ERROR(-20203, 'Raporlama böleni sıfır olamaz (ZERO_DIVIDE).');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20299,
            'Ödeme toplamı hesaplanırken beklenmeyen hata: '
            || SUBSTR(SQLERRM, 1, 300), TRUE);
END fn_P15_get_sum;
/

-- ÜYE 3 241001405 - Zeynep Koz
-- Girilen ID ile programın adını ve hazırlayan kişiyi bulur. Boş veya bulunamayan ID için mesaj döndürür.
CREATE OR REPLACE FUNCTION fn_P15_get_lookup (
    p_id IN NUMBER
)
RETURN VARCHAR2
AS
    v_title VARCHAR2(150);
    v_author VARCHAR2(100);
BEGIN
    IF p_id IS NULL THEN
        RETURN 'Program ID bos olamaz.';
    END IF;

    SELECT TITLE, AUTHOR
    INTO v_title, v_author
    FROM P15_T7
    WHERE P15_T7_ID = p_id;

    RETURN v_title || ' - ' || v_author;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'Program bulunamadi.';
END;
/

-- =================================================================
-- 5. TRIGGERLAR VE VIEW
-- =================================================================

-- ÜYE 1 221002083 - Arif Yarencik
-- Üyelik paketi silinmeden önce eski kaydın bilgilerini ekrana yazdırır.
CREATE OR REPLACE TRIGGER trg_P15_1
BEFORE DELETE ON P15_T1
FOR EACH ROW
BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'TRIGGER (trg_P15_1 - BEFORE DELETE): Silinen kayit -> ID=' || :OLD.P15_T1_ID ||
        ', TITLE="' || :OLD.TITLE || '", YEAR=' || :OLD.YEAR
    );
END trg_P15_1;
/

-- ÜYE 2 231001062 - Yiğit Yavuz Tok
-- Ödeme ekleme işlemlerinde kullanacağımız görünümü oluşturuyoruz.
CREATE OR REPLACE VIEW P15_V_PAYMENT_INSERT AS
SELECT P15_T2_ID, AMOUNT, STATUS, "DATE"
  FROM P15_T2;

-- View üzerinden gelen ödeme bilgilerini kontrol edip gerçek tabloya ekler.
CREATE OR REPLACE TRIGGER trg_P15_2
INSTEAD OF INSERT ON P15_V_PAYMENT_INSERT
FOR EACH ROW
BEGIN
    IF :NEW.P15_T2_ID IS NULL OR :NEW.P15_T2_ID <= 0
       OR :NEW.P15_T2_ID <> TRUNC(:NEW.P15_T2_ID) THEN
        RAISE_APPLICATION_ERROR(-20301, 'Yeni ödeme ID pozitif bir tam sayı olmalıdır.');
    END IF;

    IF :NEW.AMOUNT IS NULL OR :NEW.AMOUNT < 0
       OR :NEW.AMOUNT > 9999999999.99 THEN
        RAISE_APPLICATION_ERROR(-20302, 'Yeni ödeme tutarı geçersiz veya NULL.');
    END IF;

    IF :NEW.STATUS IS NULL OR :NEW.STATUS NOT IN ('PAID', 'PENDING', 'CANCELLED') THEN
        RAISE_APPLICATION_ERROR(-20303,
            'Yeni ödeme durumu PAID, PENDING veya CANCELLED olmalıdır.');
    END IF;

    -- View sütunu DATE tipindedir; metin dönüşümü çağıran taraftadır.
    IF :NEW."DATE" IS NULL THEN
        RAISE_APPLICATION_ERROR(-20304, 'Yeni ödeme tarihi NULL olamaz.');
    END IF;

    INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE")
    VALUES (:NEW.P15_T2_ID, :NEW.AMOUNT, :NEW.STATUS, :NEW."DATE");

    DBMS_OUTPUT.PUT_LINE('View üzerinden ödeme eklendi. ID=' || :NEW.P15_T2_ID);
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20305, 'Bu ödeme ID zaten kayıtlı; ekleme yapılmadı.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20399,
            'View üzerinden ödeme eklenirken beklenmeyen hata: '
            || SUBSTR(SQLERRM, 1, 300), TRUE);
END trg_P15_2;
/

-- ÜYE 3 241001405 - Zeynep Koz
-- Ödeme eklenmeden önce negatif tutarı engeller, boş durum ve tarih alanlarını doldurur.
CREATE OR REPLACE TRIGGER trg_P15_3
BEFORE INSERT ON P15_T8
FOR EACH ROW
BEGIN
    -- Negatif odeme kontrolu
    IF :NEW.AMOUNT < 0 THEN
        RAISE_APPLICATION_ERROR(-20016,
            'Odeme tutari negatif olamaz.');
    END IF;

    -- Varsayilan odeme durumu
    IF :NEW.STATUS IS NULL THEN
        :NEW.STATUS := 'PENDING';
    END IF;

    -- Varsayilan odeme tarihi
    IF :NEW."DATE" IS NULL THEN
        :NEW."DATE" := SYSDATE;
    END IF;
END;
/

-- =================================================================
-- 6. EXCEPTION TEST BLOKLARI (VERİ DEĞİŞTİRMEZ)
-- =================================================================

-- ÜYE 1 221002083 - Arif Yarencik
-- Aynı üyelik paketini tekrar eklemeyi deneyip mükerrer kayıt hatasını kontrol ediyoruz.
BEGIN
    SAVEPOINT exception_test;
    BEGIN
        prc_P15_add_main('Aylik Standart Uyelik Paketi', 'Salon Yonetimi', 2025);
        RAISE_APPLICATION_ERROR(-20990, 'Beklenen hata olusmadi.');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE != -20011 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('Beklenen exception: ' || SQLERRM);
    END;
    ROLLBACK TO exception_test;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO exception_test;
    RAISE;
END;
/

-- ÜYE 2 231001062 - Yiğit Yavuz Tok
-- Takvimde olmayan bir tarih gönderip tarih doğrulamasını kontrol ediyoruz.
BEGIN
    SAVEPOINT exception_test;
    BEGIN
        prc_P15_add_aux(1, 1200, 'PAID', '2026-02-30');
        RAISE_APPLICATION_ERROR(-20990, 'Beklenen hata olusmadi.');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE != -20104 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('Beklenen exception: ' || SQLERRM);
    END;
    ROLLBACK TO exception_test;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO exception_test;
    RAISE;
END;
/

-- ÜYE 3 241001405 - Zeynep Koz
-- Negatif ödeme limiti gönderip kendi exception kontrolümüzü deniyoruz.
BEGIN
    SAVEPOINT exception_test;
    BEGIN
        prc_P15_add_process(-500);
        RAISE_APPLICATION_ERROR(-20990, 'Beklenen hata olusmadi.');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE != -20015 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('Beklenen exception: ' || SQLERRM);
    END;
    ROLLBACK TO exception_test;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO exception_test;
    RAISE;
END;
/

-- =================================================================
-- 7. İLİŞKİSEL SELECT SORGULARI
-- =================================================================

-- ÜYE 2 231001062 - Yiğit Yavuz Tok
-- Ödeme ve detay bilgilerini REF_ID üzerinden birleştirip her detayın toplam tutarını gösteriyoruz.
SELECT p.P15_T2_ID                    AS ODEME_ID,
       p.STATUS                       AS ODEME_DURUMU,
       TO_CHAR(p."DATE", 'YYYY-MM-DD') AS ODEME_TARIHI,
       p.AMOUNT                       AS ODEME_TUTARI,
       d.P15_T3_ID                     AS DETAY_ID,
       d.QTY                          AS MIKTAR,
       d.PRICE                        AS BIRIM_FIYAT,
       d.QTY * d.PRICE                 AS DETAY_TOPLAMI
  FROM P15_T2 p
 INNER JOIN P15_T3 d ON d.REF_ID = p.P15_T2_ID
 ORDER BY p.P15_T2_ID, d.P15_T3_ID;

-- ÜYE 1 221002083 - Arif Yarencik
-- Ödeme durumlarına göre kayıt sayısını, toplam miktarı ve detay tutarını hesaplıyoruz.
SELECT p.STATUS AS ODEME_DURUMU,
       COUNT(DISTINCT p.P15_T2_ID) AS ODEME_ADEDI,
       SUM(d.QTY) AS TOPLAM_MIKTAR,
       SUM(d.QTY * d.PRICE) AS DETAY_TOPLAMI
FROM P15_T2 p JOIN P15_T3 d ON d.REF_ID = p.P15_T2_ID
GROUP BY p.STATUS
ORDER BY p.STATUS;

-- =================================================================
-- 8. KURULUM KONTROLÜ
-- =================================================================
-- Her tabloda 10 örnek kayıt bulunduğunu kontrol ediyoruz.
SELECT 'P15_T1' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T1
UNION ALL
SELECT 'P15_T2' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T2
UNION ALL
SELECT 'P15_T3' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T3
UNION ALL
SELECT 'P15_T4' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T4
UNION ALL
SELECT 'P15_T5' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T5
UNION ALL
SELECT 'P15_T6' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T6
UNION ALL
SELECT 'P15_T7' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T7
UNION ALL
SELECT 'P15_T8' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T8;

-- Oluşturduğumuz nesnelerin geçerli (VALID) olup olmadığını kontrol ediyoruz.
SELECT OBJECT_NAME, OBJECT_TYPE, STATUS FROM USER_OBJECTS
WHERE OBJECT_NAME LIKE 'P15_%' OR OBJECT_NAME LIKE 'PRC_P15_%'
OR OBJECT_NAME LIKE 'FN_P15_%' OR OBJECT_NAME LIKE 'TRG_P15_%'
OR OBJECT_NAME LIKE 'SEQ_P15_%'
ORDER BY OBJECT_TYPE, OBJECT_NAME;

-- Derleme hatası varsa nesne adı ve hata konumu burada görünür.
SELECT NAME, TYPE, LINE, POSITION, TEXT FROM USER_ERRORS
WHERE ATTRIBUTE = 'ERROR' ORDER BY NAME, LINE, POSITION;

SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_TYPE IN (
    'PROCEDURE',
    'FUNCTION',
    'TRIGGER',
    'SEQUENCE',
    'VIEW'
)
ORDER BY OBJECT_TYPE, OBJECT_NAME;