-- Veritabani.sql kurulduktan sonra F5 ile çalıştırıyoruz.
-- Test kayıtları geri alınır; sequence değerleri geri alınmaz.
SET SERVEROUTPUT ON
SET SQLBLANKLINES ON

-- UYE 1 221002083 - Arif Yarencik
-- Paket eklemeyi, tekrar ekleme hatasını ve silme triggerını deniyoruz.
DECLARE
    v_id NUMBER;
BEGIN
    SAVEPOINT test_uye1;
    prc_P15_add_main('TEST Fonksiyonel Paket', 'Test Antrenor', 2026);
    SELECT P15_T1_ID INTO v_id FROM P15_T1
    WHERE TITLE = 'TEST Fonksiyonel Paket' AND YEAR = 2026;
    BEGIN
        prc_P15_add_main('Aylik Standart Uyelik Paketi', 'Salon Yonetimi', 2025);
        RAISE_APPLICATION_ERROR(-20990, 'Duplicate testi basarisiz.');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE != -20011 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('Duplicate testi basarili: ' || SQLERRM);
    END;
    DELETE FROM P15_T1 WHERE P15_T1_ID = v_id;
    ROLLBACK TO test_uye1;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO test_uye1;
    RAISE;
END;
/
SELECT fn_P15_get_count(2026) AS KAYIT_SAYISI_2026 FROM DUAL;
SELECT fn_P15_get_count(2035) AS KAYIT_SAYISI_2035 FROM DUAL;

-- UYE 3 241001405 - Zeynep Koz
-- Ödeme raporunu filtresiz, filtreli ve geçersiz limit ile deniyoruz.
BEGIN
    prc_P15_add_process;
    prc_P15_add_process(2000);
    BEGIN
        prc_P15_add_process(-500);
        RAISE_APPLICATION_ERROR(-20990, 'Negatif limit testi basarisiz.');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE != -20015 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('Negatif limit testi basarili: ' || SQLERRM);
    END;
END;
/
SELECT fn_P15_get_lookup(1) AS PROGRAM_BILGISI FROM DUAL;
SELECT fn_P15_get_lookup(999) AS PROGRAM_BILGISI FROM DUAL;
SELECT fn_P15_get_lookup(NULL) AS PROGRAM_BILGISI FROM DUAL;

-- Boş alanların otomatik doldurulmasını ve negatif tutarın reddedilmesini kontrol ediyoruz.
DECLARE
    v_status P15_T8.STATUS%TYPE;
    v_date DATE;
BEGIN
    SAVEPOINT test_uye3;
    INSERT INTO P15_T8 VALUES (90001, 2000, NULL, NULL);
    SELECT STATUS, "DATE" INTO v_status, v_date FROM P15_T8 WHERE P15_T8_ID = 90001;
    IF v_status != 'PENDING' OR v_date IS NULL THEN
        RAISE_APPLICATION_ERROR(-20990, 'Varsayilan deger testi basarisiz.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('Trigger testi: ' || v_status || ' / ' || TO_CHAR(v_date,'YYYY-MM-DD'));
    BEGIN
        INSERT INTO P15_T8 VALUES (90002, -500, 'PAID', SYSDATE);
        RAISE_APPLICATION_ERROR(-20990, 'Negatif odeme testi basarisiz.');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE != -20016 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('Negatif odeme testi basarili: ' || SQLERRM);
    END;
    ROLLBACK TO test_uye3;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO test_uye3;
    RAISE;
END;
/
SELECT COUNT(*) AS ODEME_ADEDI FROM P15_T8;


-- ÜYE 2 231001062 - Yiğit Yavuz Tok
-- Ödeme işlemleri, tablo kısıtları ve ilişkisel sorgular için ayrıntılı testler.
-- Beklenen hata kodlarını karşılaştırıyoruz ve test verilerini geri alıyoruz.

SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF

PROMPT === NESNE VE DERLEME DURUMU: 7 VALID NESNE BEKLENİR ===
SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
  FROM USER_OBJECTS
 WHERE OBJECT_NAME IN ('P15_T2', 'P15_T3', 'P15_T4', 'PRC_P15_ADD_AUX',
                       'FN_P15_GET_SUM', 'P15_V_PAYMENT_INSERT', 'TRG_P15_2')
 ORDER BY OBJECT_TYPE, OBJECT_NAME;

SELECT NAME, TYPE, ATTRIBUTE, LINE, POSITION, TEXT
  FROM USER_ERRORS
 WHERE NAME IN ('PRC_P15_ADD_AUX', 'FN_P15_GET_SUM',
                'P15_V_PAYMENT_INSERT', 'TRG_P15_2')
 ORDER BY NAME, SEQUENCE;

PROMPT === CONSTRAINT LİSTESİ: ENABLED / VALIDATED BEKLENİR ===
SELECT TABLE_NAME, CONSTRAINT_NAME, CONSTRAINT_TYPE, STATUS, VALIDATED
  FROM USER_CONSTRAINTS
 WHERE TABLE_NAME IN ('P15_T2', 'P15_T3', 'P15_T4')
 ORDER BY TABLE_NAME, CONSTRAINT_TYPE, CONSTRAINT_NAME;

DECLARE
    l_checks       PLS_INTEGER := 0;
    l_failures     PLS_INTEGER := 0;
    l_count        NUMBER;
    l_value        NUMBER;
    l_paid         NUMBER;
    l_pending      NUMBER;
    l_cancelled    NUMBER;
    l_scaled       NUMBER;
    l_amount       P15_T2.AMOUNT%TYPE;
    l_status       P15_T2.STATUS%TYPE;
    l_date         P15_T2."DATE"%TYPE;
    l_root_set     BOOLEAN := FALSE;

    -- Test öncesindeki kayıtları bellekte saklıyoruz; sonunda tüm alanları karşılaştıracağız.
    TYPE t_t2_rows IS TABLE OF P15_T2%ROWTYPE;
    TYPE t_t3_rows IS TABLE OF P15_T3%ROWTYPE;
    TYPE t_t4_rows IS TABLE OF P15_T4%ROWTYPE;
    l_t2_before t_t2_rows;
    l_t2_after  t_t2_rows;
    l_t3_before t_t3_rows;
    l_t3_after  t_t3_rows;
    l_t4_before t_t4_rows;
    l_t4_after  t_t4_rows;

    PROCEDURE check_result(p_label IN VARCHAR2, p_ok IN BOOLEAN) IS
    BEGIN
        l_checks := l_checks + 1;
        IF p_ok THEN
            DBMS_OUTPUT.PUT_LINE('BAŞARILI | ' || p_label);
        ELSE
            l_failures := l_failures + 1;
            DBMS_OUTPUT.PUT_LINE('BAŞARISIZ | ' || p_label);
        END IF;
    END check_result;

    PROCEDURE check_number(p_label IN VARCHAR2, p_actual IN NUMBER,
                           p_expected IN NUMBER) IS
    BEGIN
        check_result(p_label || ' (beklenen=' || p_expected
            || ', gelen=' || NVL(TO_CHAR(p_actual), 'NULL') || ')',
            p_actual = p_expected);
    END check_number;

    -- Hata beklediğimiz işlemlerde doğru hata kodunun ve gerekiyorsa mesajın geldiğini kontrol ediyoruz.

    PROCEDURE expect_error(p_label IN VARCHAR2, p_statement IN VARCHAR2,
                           p_expected_code IN NUMBER,
                           p_expected_text IN VARCHAR2 DEFAULT NULL) IS
        l_actual_code NUMBER := 0;
        l_message VARCHAR2(4000) := 'İşlem hata üretmeden tamamlandı.';
    BEGIN
        SAVEPOINT p15_case;
        BEGIN
            EXECUTE IMMEDIATE p_statement;
        EXCEPTION
            WHEN OTHERS THEN
                l_actual_code := SQLCODE;
                l_message := SQLERRM;
        END;
        -- Yanlışlıkla başarılı olan INSERT/UPDATE de burada geri alınır.
        ROLLBACK TO p15_case;
        check_result(p_label || ' (beklenen kod=' || p_expected_code
            || ', gelen=' || l_actual_code || ')',
            l_actual_code = p_expected_code
            AND (p_expected_text IS NULL OR INSTR(l_message, p_expected_text) > 0));
        DBMS_OUTPUT.PUT_LINE('    ' || SUBSTR(l_message, 1, 400));
    END expect_error;
BEGIN
    SAVEPOINT p15_test_start;
    l_root_set := TRUE;

    SELECT * BULK COLLECT INTO l_t2_before FROM P15_T2 ORDER BY P15_T2_ID;
    SELECT * BULK COLLECT INTO l_t3_before FROM P15_T3 ORDER BY P15_T3_ID;
    SELECT * BULK COLLECT INTO l_t4_before FROM P15_T4 ORDER BY P15_T4_ID;

    DBMS_OUTPUT.PUT_LINE('=== YAPI VE BAŞLANGIÇ KONTROLLERİ / TEST 1, 2, 3, 17 ===');
    SELECT COUNT(*) INTO l_count FROM USER_TABLES
     WHERE TABLE_NAME IN ('P15_T2', 'P15_T3', 'P15_T4');
    check_number('Üç tablo oluşturuldu', l_count, 3);
    check_number('P15_T2 başlangıç kayıt sayısı', l_t2_before.COUNT, 10);
    check_number('P15_T3 başlangıç kayıt sayısı', l_t3_before.COUNT, 10);
    check_number('P15_T4 başlangıç kayıt sayısı', l_t4_before.COUNT, 10);

    SELECT COUNT(*) INTO l_count FROM USER_OBJECTS
     WHERE (OBJECT_NAME IN ('P15_T2', 'P15_T3', 'P15_T4') AND OBJECT_TYPE = 'TABLE'
         OR OBJECT_NAME = 'PRC_P15_ADD_AUX' AND OBJECT_TYPE = 'PROCEDURE'
         OR OBJECT_NAME = 'FN_P15_GET_SUM' AND OBJECT_TYPE = 'FUNCTION'
         OR OBJECT_NAME = 'P15_V_PAYMENT_INSERT' AND OBJECT_TYPE = 'VIEW'
         OR OBJECT_NAME = 'TRG_P15_2' AND OBJECT_TYPE = 'TRIGGER')
       AND STATUS = 'VALID';
    check_number('Doğru türlerde 7 VALID nesne', l_count, 7);

    SELECT COUNT(*) INTO l_count FROM USER_ERRORS
     WHERE NAME IN ('PRC_P15_ADD_AUX', 'FN_P15_GET_SUM',
                    'P15_V_PAYMENT_INSERT', 'TRG_P15_2')
       AND ATTRIBUTE = 'ERROR';
    check_number('Derleme hatası yok', l_count, 0);

    SELECT COUNT(*) INTO l_count FROM USER_TAB_COLUMNS
     WHERE TABLE_NAME IN ('P15_T2', 'P15_T3', 'P15_T4');
    check_number('Şemadaki toplam sütun sayısı', l_count, 11);

    -- Sütun tiplerini, uzunluklarını ve boş değer kurallarını kontrol ediyoruz.
    WITH expected_columns AS (
        SELECT 'P15_T2' tn, 'P15_T2_ID' cn, 'NUMBER' dt, -1 pr, -1 sc, 0 len FROM DUAL
        UNION ALL SELECT 'P15_T2', 'AMOUNT', 'NUMBER', 12, 2, 0 FROM DUAL
        UNION ALL SELECT 'P15_T2', 'STATUS', 'VARCHAR2', -1, -1, 20 FROM DUAL
        UNION ALL SELECT 'P15_T2', 'DATE', 'DATE', -1, -1, 0 FROM DUAL
        UNION ALL SELECT 'P15_T3', 'P15_T3_ID', 'NUMBER', -1, -1, 0 FROM DUAL
        UNION ALL SELECT 'P15_T3', 'REF_ID', 'NUMBER', -1, -1, 0 FROM DUAL
        UNION ALL SELECT 'P15_T3', 'QTY', 'NUMBER', -1, -1, 0 FROM DUAL
        UNION ALL SELECT 'P15_T3', 'PRICE', 'NUMBER', 12, 2, 0 FROM DUAL
        UNION ALL SELECT 'P15_T4', 'P15_T4_ID', 'NUMBER', -1, -1, 0 FROM DUAL
        UNION ALL SELECT 'P15_T4', 'NAME', 'VARCHAR2', -1, -1, 100 FROM DUAL
        UNION ALL SELECT 'P15_T4', 'CREATED_DATE', 'DATE', -1, -1, 0 FROM DUAL
    )
    SELECT COUNT(*) INTO l_count
      FROM expected_columns e
      JOIN USER_TAB_COLUMNS c ON c.TABLE_NAME = e.tn AND c.COLUMN_NAME = e.cn
     WHERE c.DATA_TYPE = e.dt AND NVL(c.DATA_PRECISION, -1) = e.pr
       AND NVL(c.DATA_SCALE, -1) = e.sc
       AND (e.dt <> 'VARCHAR2' OR c.CHAR_LENGTH = e.len)
       AND c.NULLABLE = 'N';
    check_number('11 sütunun adı, tipi, uzunluğu ve NOT NULL durumu', l_count, 11);

    SELECT COUNT(*) INTO l_count FROM USER_CONSTRAINTS
     WHERE TABLE_NAME IN ('P15_T2', 'P15_T3', 'P15_T4')
       AND CONSTRAINT_NAME IN ('P15_T2_PK', 'P15_T3_PK', 'P15_T4_PK',
           'P15_T3_T2_FK', 'P15_T2_AMOUNT_CK', 'P15_T2_STATUS_CK',
           'P15_T3_QTY_CK', 'P15_T3_PRICE_CK')
       AND STATUS = 'ENABLED' AND VALIDATED = 'VALIDATED';
    check_number('3 PK, 1 FK ve 4 CHECK etkin ve doğrulanmış', l_count, 8);

    SELECT COUNT(*) INTO l_count FROM USER_CONSTRAINTS
     WHERE TABLE_NAME IN ('P15_T2', 'P15_T3', 'P15_T4') AND CONSTRAINT_TYPE = 'P';
    check_number('Her tabloda bir PK', l_count, 3);
    SELECT COUNT(*) INTO l_count FROM USER_CONSTRAINTS
     WHERE TABLE_NAME IN ('P15_T2', 'P15_T3', 'P15_T4') AND CONSTRAINT_TYPE = 'R';
    check_number('Yalnızca bir FK', l_count, 1);
    SELECT COUNT(*) INTO l_count FROM USER_CONSTRAINTS
     WHERE TABLE_NAME IN ('P15_T2', 'P15_T3', 'P15_T4') AND CONSTRAINT_TYPE = 'U';
    check_number('Gereksiz UNIQUE yok', l_count, 0);

    SELECT COUNT(*) INTO l_count
      FROM USER_CONSTRAINTS fk
      JOIN USER_CONS_COLUMNS fc ON fc.CONSTRAINT_NAME = fk.CONSTRAINT_NAME
      JOIN USER_CONSTRAINTS pk ON pk.CONSTRAINT_NAME = fk.R_CONSTRAINT_NAME
                            AND fk.R_OWNER = USER
      JOIN USER_CONS_COLUMNS pc ON pc.CONSTRAINT_NAME = pk.CONSTRAINT_NAME
                              AND pc.POSITION = fc.POSITION
     WHERE fk.CONSTRAINT_NAME = 'P15_T3_T2_FK' AND fk.CONSTRAINT_TYPE = 'R'
       AND fc.TABLE_NAME = 'P15_T3' AND fc.COLUMN_NAME = 'REF_ID'
       AND pc.TABLE_NAME = 'P15_T2' AND pc.COLUMN_NAME = 'P15_T2_ID';
    check_number('FK sütunları P15_T3.REF_ID -> P15_T2.P15_T2_ID', l_count, 1);

    SELECT COUNT(*) INTO l_count FROM USER_TRIGGERS
     WHERE TRIGGER_NAME = 'TRG_P15_2' AND TABLE_NAME = 'P15_V_PAYMENT_INSERT'
       AND TRIGGER_TYPE = 'INSTEAD OF' AND TRIGGERING_EVENT = 'INSERT'
       AND BASE_OBJECT_TYPE = 'VIEW' AND STATUS = 'ENABLED';
    check_number('View üzerinde etkin INSTEAD OF INSERT trigger', l_count, 1);

    DBMS_OUTPUT.PUT_LINE('=== BAŞARILI SENARYOLAR / PROSEDÜR / TEST 4 ===');
    SAVEPOINT p15_case;
    DBMS_OUTPUT.PUT_LINE('Önce: ID=1, tutar=1200, durum=PAID, tarih=2026-01-05');
    prc_P15_add_aux(1, 1750, 'PAID', '2026-04-01');
    SELECT AMOUNT, STATUS, "DATE" INTO l_amount, l_status, l_date
      FROM P15_T2 WHERE P15_T2_ID = 1;
    check_result('Prosedür tüm alanları güncelledi: 1750 / PAID / 2026-04-01',
        l_amount = 1750 AND l_status = 'PAID' AND l_date = DATE '2026-04-01');
    ROLLBACK TO p15_case;

    SAVEPOINT p15_case;
    prc_P15_add_aux(1, 0, 'PENDING', '2024-02-29');
    SELECT AMOUNT, STATUS, "DATE" INTO l_amount, l_status, l_date
      FROM P15_T2 WHERE P15_T2_ID = 1;
    check_result('Sıfır tutar ve gerçek artık gün kabul edilir',
        l_amount = 0 AND l_status = 'PENDING' AND l_date = DATE '2024-02-29');
    ROLLBACK TO p15_case;

    DBMS_OUTPUT.PUT_LINE('=== BAŞARISIZ İŞLEM SENARYOLARI / PROSEDÜR / TEST 5-8 ===');
    expect_error('Yanlış tarih biçimi',
        q'[BEGIN prc_P15_add_aux(1, 100, 'PAID', '05/01/2026'); END;]', -20104, 'YYYY-MM-DD');
    expect_error('Eksik haneli tarih',
        q'[BEGIN prc_P15_add_aux(1, 100, 'PAID', '2026-1-05'); END;]', -20104);
    expect_error('Tarihin sonunda boşluk',
        q'[BEGIN prc_P15_add_aux(1, 100, 'PAID', '2026-01-05 '); END;]', -20104);
    expect_error('Takvimde olmayan 30 Şubat',
        q'[BEGIN prc_P15_add_aux(1, 100, 'PAID', '2026-02-30'); END;]', -20104);
    expect_error('Artık yıl olmayan yılda 29 Şubat',
        q'[BEGIN prc_P15_add_aux(1, 100, 'PAID', '2026-02-29'); END;]', -20104);
    expect_error('NULL tarih',
        q'[BEGIN prc_P15_add_aux(1, 100, 'PAID', NULL); END;]', -20104);
    expect_error('NULL ID',
        q'[BEGIN prc_P15_add_aux(NULL, 100, 'PAID', '2026-01-05'); END;]', -20101);
    expect_error('Sıfır ID',
        q'[BEGIN prc_P15_add_aux(0, 100, 'PAID', '2026-01-05'); END;]', -20101);
    expect_error('Negatif ID',
        q'[BEGIN prc_P15_add_aux(-1, 100, 'PAID', '2026-01-05'); END;]', -20101);
    expect_error('Kesirli ID',
        q'[BEGIN prc_P15_add_aux(1.5, 100, 'PAID', '2026-01-05'); END;]', -20101);
    expect_error('NULL tutar',
        q'[BEGIN prc_P15_add_aux(1, NULL, 'PAID', '2026-01-05'); END;]', -20102);
    expect_error('Negatif tutar',
        q'[BEGIN prc_P15_add_aux(1, -100, 'PAID', '2026-01-05'); END;]', -20102);
    expect_error('NUMBER(12,2) sınırı dışındaki tutar',
        q'[BEGIN prc_P15_add_aux(1, 10000000000, 'PAID', '2026-01-05'); END;]', -20102);
    expect_error('Geçersiz ödeme durumu',
        q'[BEGIN prc_P15_add_aux(1, 100, 'UNKNOWN', '2026-01-05'); END;]', -20103);
    expect_error('NULL ödeme durumu',
        q'[BEGIN prc_P15_add_aux(1, 100, NULL, '2026-01-05'); END;]', -20103);
    expect_error('Mevcut olmayan ödeme ID',
        q'[BEGIN prc_P15_add_aux(900001, 100, 'PAID', '2026-01-05'); END;]', -20105);

    DBMS_OUTPUT.PUT_LINE('=== BAŞARILI SENARYOLAR / FONKSİYON / TEST 9-10 ===');
    -- Fonksiyonu SELECT içinde çağırarak farklı ödeme durumlarının toplamını kontrol ediyoruz.
    SELECT fn_P15_get_sum(), fn_P15_get_sum('PAID'),
           fn_P15_get_sum('PENDING'), fn_P15_get_sum('CANCELLED'),
           fn_P15_get_sum(NULL, 1000)
      INTO l_value, l_paid, l_pending, l_cancelled, l_scaled FROM DUAL;
    check_number('Varsayılan toplam (TL)', l_value, 25700);
    check_number('PAID toplamı', l_paid, 15000);
    check_number('PENDING toplamı', l_pending, 9000);
    check_number('CANCELLED toplamı', l_cancelled, 1700);
    check_number('Bin TL cinsinden toplam', l_scaled, 25.7);
    check_number('Durum toplamlarının toplamı', l_paid + l_pending + l_cancelled, l_value);

    -- Filtrenin hiç satır bulmadığı senaryoda SUM -> NULL, NVL -> 0.
    SAVEPOINT p15_case;
    UPDATE P15_T2 SET STATUS = 'PAID' WHERE STATUS = 'PENDING';
    SELECT fn_P15_get_sum('PENDING') INTO l_value FROM DUAL;
    check_number('Boş küme toplamı NVL ile sıfır', l_value, 0);
    ROLLBACK TO p15_case;

    DBMS_OUTPUT.PUT_LINE('=== FONKSİYON HATA SENARYOLARI / TEST 11 ===');
    expect_error('Gerçek bölmede ZERO_DIVIDE yakalanır',
        q'[DECLARE n NUMBER; BEGIN n := fn_P15_get_sum(NULL, 0); END;]', -20203, 'ZERO_DIVIDE');
    expect_error('Negatif raporlama böleni',
        q'[DECLARE n NUMBER; BEGIN n := fn_P15_get_sum(NULL, -1); END;]', -20202);
    expect_error('NULL raporlama böleni',
        q'[DECLARE n NUMBER; BEGIN n := fn_P15_get_sum(NULL, NULL); END;]', -20202);
    expect_error('Geçersiz toplam filtresi',
        q'[DECLARE n NUMBER; BEGIN n := fn_P15_get_sum('UNKNOWN'); END;]', -20201);

    DBMS_OUTPUT.PUT_LINE('=== BAŞARILI SENARYOLAR / TRIGGER / TEST 12 ===');
    SAVEPOINT p15_case;
    INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
    VALUES (900001, 2250, 'PENDING', DATE '2026-04-02');
    SELECT COUNT(*) INTO l_count FROM P15_T2
     WHERE P15_T2_ID = 900001 AND AMOUNT = 2250 AND STATUS = 'PENDING'
       AND "DATE" = DATE '2026-04-02';
    check_number('View INSERT gerçek tabloya ulaştı: ID=900001, 2250, PENDING, 2026-04-02',
                 l_count, 1);
    SELECT COUNT(*) INTO l_count FROM P15_T2;
    check_number('Geçici eklemeden sonra ödeme sayısı', l_count, 11);
    ROLLBACK TO p15_case;
    SELECT COUNT(*) INTO l_count FROM P15_T2 WHERE P15_T2_ID = 900001;
    check_number('ROLLBACK sonrası geçici ödeme kaldırıldı', l_count, 0);

    DBMS_OUTPUT.PUT_LINE('=== TRIGGER HATA SENARYOLARI / TEST 13-14 ===');
    expect_error('View NULL ID',
        q'[INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (NULL, 100, 'PAID', DATE '2026-04-02')]', -20301);
    expect_error('View negatif ID',
        q'[INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (-1, 100, 'PAID', DATE '2026-04-02')]', -20301);
    expect_error('View kesirli ID',
        q'[INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (1.5, 100, 'PAID', DATE '2026-04-02')]', -20301);
    expect_error('View negatif tutar',
        q'[INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (900001, -100, 'PAID', DATE '2026-04-02')]', -20302);
    expect_error('View NULL tutar',
        q'[INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (900001, NULL, 'PAID', DATE '2026-04-02')]', -20302);
    expect_error('View geçersiz ödeme durumu',
        q'[INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (900001, 100, 'UNKNOWN', DATE '2026-04-02')]', -20303);
    expect_error('View NULL ödeme durumu',
        q'[INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (900001, 100, NULL, DATE '2026-04-02')]', -20303);
    expect_error('View NULL tarih',
        q'[INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (900001, 100, 'PAID', NULL)]', -20304);
    expect_error('View duplicate ID / DUP_VAL_ON_INDEX',
        q'[INSERT INTO P15_V_PAYMENT_INSERT (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (1, 100, 'PAID', DATE '2026-04-02')]', -20305);

    DBMS_OUTPUT.PUT_LINE('=== TABLO CONSTRAINT HATA SENARYOLARI / TEST 3, 15 ===');
    -- Triggerı atlayıp doğrudan tabloların kendi kısıtlarını deneriz.
    expect_error('T2 Primary Key duplicate',
        q'[INSERT INTO P15_T2 (P15_T2_ID, AMOUNT, STATUS, "DATE")
           VALUES (1, 100, 'PAID', DATE '2026-04-02')]', -1, 'P15_T2_PK');
    expect_error('T3 Primary Key duplicate',
        q'[INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE)
           VALUES (1, 1, 1, 100)]', -1, 'P15_T3_PK');
    expect_error('T4 Primary Key duplicate',
        q'[INSERT INTO P15_T4 (P15_T4_ID, NAME, CREATED_DATE)
           VALUES (1, 'Test Antrenörü', DATE '2026-04-02')]', -1, 'P15_T4_PK');
    expect_error('T2 negatif tutar CHECK',
        q'[UPDATE P15_T2 SET AMOUNT = -1 WHERE P15_T2_ID = 1]', -2290, 'P15_T2_AMOUNT_CK');
    expect_error('T2 durum CHECK',
        q'[UPDATE P15_T2 SET STATUS = 'UNKNOWN' WHERE P15_T2_ID = 1]', -2290, 'P15_T2_STATUS_CK');
    expect_error('T3 sıfır miktar CHECK',
        q'[UPDATE P15_T3 SET QTY = 0 WHERE P15_T3_ID = 1]', -2290, 'P15_T3_QTY_CK');
    expect_error('T3 negatif miktar CHECK',
        q'[UPDATE P15_T3 SET QTY = -1 WHERE P15_T3_ID = 1]', -2290, 'P15_T3_QTY_CK');
    expect_error('T3 kesirli miktar CHECK',
        q'[UPDATE P15_T3 SET QTY = 1.5 WHERE P15_T3_ID = 1]', -2290, 'P15_T3_QTY_CK');
    expect_error('T3 negatif fiyat CHECK',
        q'[UPDATE P15_T3 SET PRICE = -1 WHERE P15_T3_ID = 1]', -2290, 'P15_T3_PRICE_CK');
    expect_error('T2 tutar NOT NULL',
        q'[UPDATE P15_T2 SET AMOUNT = NULL WHERE P15_T2_ID = 1]', -1407, 'AMOUNT');
    expect_error('T2 durum NOT NULL',
        q'[UPDATE P15_T2 SET STATUS = NULL WHERE P15_T2_ID = 1]', -1407, 'STATUS');
    expect_error('T2 tarih NOT NULL',
        q'[UPDATE P15_T2 SET "DATE" = NULL WHERE P15_T2_ID = 1]', -1407, 'DATE');
    expect_error('T3 REF_ID NOT NULL',
        q'[UPDATE P15_T3 SET REF_ID = NULL WHERE P15_T3_ID = 1]', -1407, 'REF_ID');
    expect_error('T3 miktar NOT NULL',
        q'[UPDATE P15_T3 SET QTY = NULL WHERE P15_T3_ID = 1]', -1407, 'QTY');
    expect_error('T3 fiyat NOT NULL',
        q'[UPDATE P15_T3 SET PRICE = NULL WHERE P15_T3_ID = 1]', -1407, 'PRICE');
    expect_error('T4 antrenör adı NOT NULL',
        q'[UPDATE P15_T4 SET NAME = NULL WHERE P15_T4_ID = 1]', -1407, 'NAME');
    expect_error('T4 oluşturulma tarihi NOT NULL',
        q'[UPDATE P15_T4 SET CREATED_DATE = NULL WHERE P15_T4_ID = 1]', -1407, 'CREATED_DATE');
    expect_error('Var olmayan ödeme REF_ID / Foreign Key',
        q'[INSERT INTO P15_T3 (P15_T3_ID, REF_ID, QTY, PRICE)
           VALUES (900001, 900001, 1, 100)]', -2291, 'P15_T3_T2_FK');

    DBMS_OUTPUT.PUT_LINE('=== İLİŞKİSEL SELECT KONTROLÜ / TEST 16 ===');
    SELECT COUNT(*), NVL(SUM(d.QTY * d.PRICE), 0) INTO l_count, l_value
      FROM P15_T2 p INNER JOIN P15_T3 d ON d.REF_ID = p.P15_T2_ID;
    check_number('INNER JOIN satır sayısı', l_count, 10);
    check_number('Detayların toplamı', l_value, 25700);
    SELECT COUNT(*) INTO l_count
      FROM P15_T2 p INNER JOIN P15_T3 d ON d.REF_ID = p.P15_T2_ID
     WHERE p.AMOUNT <> d.QTY * d.PRICE;
    check_number('Başlangıçtaki ödeme/detay tutarı uyumsuzluğu', l_count, 0);

    DBMS_OUTPUT.PUT_LINE('=== BAŞLANGIÇ VERİLERİNİN KORUNMASI / TEST 18 ===');
    ROLLBACK TO p15_test_start;
    SELECT * BULK COLLECT INTO l_t2_after FROM P15_T2 ORDER BY P15_T2_ID;
    SELECT * BULK COLLECT INTO l_t3_after FROM P15_T3 ORDER BY P15_T3_ID;
    SELECT * BULK COLLECT INTO l_t4_after FROM P15_T4 ORDER BY P15_T4_ID;
    check_number('P15_T2 son kayıt sayısı', l_t2_after.COUNT, 10);
    check_number('P15_T3 son kayıt sayısı', l_t3_after.COUNT, 10);
    check_number('P15_T4 son kayıt sayısı', l_t4_after.COUNT, 10);

    IF l_t2_before.COUNT = l_t2_after.COUNT THEN
        FOR i IN 1 .. l_t2_before.COUNT LOOP
            check_result('P15_T2 satır ' || i || ' tüm başlangıç alanları korundu',
                l_t2_before(i).P15_T2_ID = l_t2_after(i).P15_T2_ID
                AND l_t2_before(i).AMOUNT = l_t2_after(i).AMOUNT
                AND l_t2_before(i).STATUS = l_t2_after(i).STATUS
                AND l_t2_before(i)."DATE" = l_t2_after(i)."DATE");
        END LOOP;
    ELSE
        check_result('P15_T2 başlangıç satır sayısı korundu', FALSE);
    END IF;
    IF l_t3_before.COUNT = l_t3_after.COUNT THEN
        FOR i IN 1 .. l_t3_before.COUNT LOOP
            check_result('P15_T3 satır ' || i || ' tüm başlangıç alanları korundu',
                l_t3_before(i).P15_T3_ID = l_t3_after(i).P15_T3_ID
                AND l_t3_before(i).REF_ID = l_t3_after(i).REF_ID
                AND l_t3_before(i).QTY = l_t3_after(i).QTY
                AND l_t3_before(i).PRICE = l_t3_after(i).PRICE);
        END LOOP;
    ELSE
        check_result('P15_T3 başlangıç satır sayısı korundu', FALSE);
    END IF;
    IF l_t4_before.COUNT = l_t4_after.COUNT THEN
        FOR i IN 1 .. l_t4_before.COUNT LOOP
            check_result('P15_T4 satır ' || i || ' tüm başlangıç alanları korundu',
                l_t4_before(i).P15_T4_ID = l_t4_after(i).P15_T4_ID
                AND l_t4_before(i).NAME = l_t4_after(i).NAME
                AND l_t4_before(i).CREATED_DATE = l_t4_after(i).CREATED_DATE);
        END LOOP;
    ELSE
        check_result('P15_T4 başlangıç satır sayısı korundu', FALSE);
    END IF;
    SELECT fn_P15_get_sum() INTO l_value FROM DUAL;
    check_number('Testlerden sonra toplam değişmedi', l_value, 25700);

    DBMS_OUTPUT.PUT_LINE('=== TEST ÖZETİ: Kontrol=' || l_checks
        || ', Başarılı=' || (l_checks - l_failures)
        || ', Başarısız=' || l_failures || ' ===');
    IF l_failures > 0 THEN
        RAISE_APPLICATION_ERROR(-20999, 'Başarısız test var; yukarıdaki BAŞARISIZ satırlarını inceleyin.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('TÜM TESTLER BAŞARILI. Başlangıç verileri geri yüklendi.');
EXCEPTION
    WHEN OTHERS THEN
        IF l_root_set THEN
            ROLLBACK TO p15_test_start;
        END IF;
        DBMS_OUTPUT.PUT_LINE('TEST BLOĞU HATA İLE SONLANDI: ' || SQLERRM);
        RAISE; -- Beklenmeyen hatalar asla başarı olarak gösterilmez.
END;
/

SELECT 'P15_T2' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T2
UNION ALL
SELECT 'P15_T3', COUNT(*) FROM P15_T3
UNION ALL
SELECT 'P15_T4', COUNT(*) FROM P15_T4;

SELECT fn_P15_get_sum()              AS TOPLAM_TL,
       fn_P15_get_sum('PAID')        AS ODENMIS_TL,
       fn_P15_get_sum('PENDING')     AS BEKLEYEN_TL,
       fn_P15_get_sum('CANCELLED')   AS IPTAL_TL,
       fn_P15_get_sum(NULL, 1000)    AS TOPLAM_BIN_TL
  FROM DUAL;

SELECT p.P15_T2_ID                     AS ODEME_ID,
       p.STATUS                        AS ODEME_DURUMU,
       TO_CHAR(p."DATE", 'YYYY-MM-DD')  AS ODEME_TARIHI,
       p.AMOUNT                        AS ODEME_TUTARI,
       d.P15_T3_ID                      AS DETAY_ID,
       d.QTY                           AS MIKTAR,
       d.PRICE                         AS BIRIM_FIYAT,
       d.QTY * d.PRICE                  AS DETAY_TOPLAMI
  FROM P15_T2 p
 INNER JOIN P15_T3 d ON d.REF_ID = p.P15_T2_ID
 ORDER BY p.P15_T2_ID, d.P15_T3_ID;

-- Son olarak tüm grubun tablo kayıt sayılarını kontrol ediyoruz.
SELECT 'P15_T1' AS TABLO, COUNT(*) AS KAYIT_SAYISI FROM P15_T1
UNION ALL
SELECT 'P15_T2', COUNT(*) FROM P15_T2
UNION ALL
SELECT 'P15_T3', COUNT(*) FROM P15_T3
UNION ALL
SELECT 'P15_T4', COUNT(*) FROM P15_T4
UNION ALL
SELECT 'P15_T5', COUNT(*) FROM P15_T5
UNION ALL
SELECT 'P15_T6', COUNT(*) FROM P15_T6
UNION ALL
SELECT 'P15_T7', COUNT(*) FROM P15_T7
UNION ALL
SELECT 'P15_T8', COUNT(*) FROM P15_T8;
