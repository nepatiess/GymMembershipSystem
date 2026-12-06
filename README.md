# Gym Membership System

Oracle SQL ve PL/SQL kullanılarak geliştirilen Spor Salonu Üyelik Sistemi, üyelik paketlerinin, üyelerin, antrenörlerin, antrenman programlarının ve ödeme bilgilerinin veri tabanı düzeyinde yönetilmesini amaçlayan bir üniversite dönem sonu projesidir.

## Teknolojiler

- Oracle AI Database 26ai Free
- Oracle SQL ve PL/SQL
- Oracle SQL Developer
- Oracle SQL Developer Data Modeler

## Proje Özellikleri

- 8 tablo ve toplam 80 örnek kayıt
- Primary Key, Foreign Key, UNIQUE, CHECK ve NOT NULL kısıtları
- 3 prosedür, 3 fonksiyon ve 3 trigger
- 3 sequence ve 1 view
- Kullanıcı tanımlı ve Oracle'ın yerleşik exception mekanizmaları
- JOIN sorguları ve ödeme raporları
- ER diyagramı ve çalışma testleri

## Veri Tabanı Tasarımı

| Tablo | Açıklama |
| --- | --- |
| `P15_T1` | Üyelik paketleri |
| `P15_T2` | Ödeme bilgileri |
| `P15_T3` | Ödeme detayları |
| `P15_T4` | Antrenör bilgileri |
| `P15_T5` | Spor salonu üyeleri |
| `P15_T6` | Paket ve kampanya kodları |
| `P15_T7` | Antrenman programları |
| `P15_T8` | Ödeme kayıtları |

`P15_T3.REF_ID` alanı, `P15_T2.P15_T2_ID` alanına Foreign Key ile bağlanır. Bu ilişki üzerinden ödeme detayları sorgulanabilir.

## PL/SQL Bileşenleri

| Tür | Nesne | Görevi |
| --- | --- | --- |
| Procedure | `prc_P15_add_main` | Üyelik paketi ekler ve mükerrer kayıtları kontrol eder. |
| Procedure | `prc_P15_add_aux` | Ödeme bilgilerini doğrular ve günceller. |
| Procedure | `prc_P15_add_process` | Minimum tutara göre ödeme raporu oluşturur. |
| Function | `fn_P15_get_count` | Belirli bir yıla ait paket sayısını döndürür. |
| Function | `fn_P15_get_sum` | Ödeme toplamını durum ve bölen parametrelerine göre hesaplar. |
| Function | `fn_P15_get_lookup` | Antrenman programının adını ve hazırlayan kişiyi döndürür. |
| Trigger | `trg_P15_1` | Silinen üyelik paketinin bilgilerini çıktı olarak gösterir. |
| Trigger | `trg_P15_2` | View üzerinden yapılan ödeme eklemelerini doğrular. |
| Trigger | `trg_P15_3` | Negatif ödemeleri engeller ve eksik durum/tarih bilgilerini tamamlar. |

## Kurulum ve Kullanım

1. Oracle Database ve Oracle SQL Developer kurulumunu tamamlayın.
2. Gerekli tablo, view, procedure, trigger ve sequence oluşturma yetkilerine sahip boş bir kullanıcı şeması hazırlayın.
3. `Veritabani.sql` dosyasını SQL Developer ile açın ve ilgili bağlantıyı seçin.
4. **F5 (Run Script)** ile dosyanın tamamını bir kez çalıştırın.
5. Kurulum tamamlandıktan sonra `Test_Tum_Grup.sql` dosyasını aynı şemada F5 ile çalıştırın.

> Kurulum dosyası boş bir şema için hazırlanmıştır. Mevcut nesnelerin üzerine tekrar çalıştırılması önerilmez.

## Örnek Sorgular

```sql
-- Belirli bir yıla ait üyelik paketi sayısı
SELECT fn_P15_get_count(2026) FROM DUAL;

-- Tahsil edilen ödemelerin toplamı
SELECT fn_P15_get_sum('PAID') FROM DUAL;

-- Antrenman programı bilgisi
SELECT fn_P15_get_lookup(1) FROM DUAL;
```

```sql
-- Minimum 2000 TL tutarındaki ödemelerin raporu
SET SERVEROUTPUT ON
BEGIN
    prc_P15_add_process(2000);
END;
/
```

## Test Sonuçları

Proje temiz bir Oracle şemasında çalıştırılmış ve aşağıdaki sonuçlar doğrulanmıştır:

- 8 tablonun her birinde 10 örnek kayıt
- 3 prosedür, 3 fonksiyon ve 3 trigger için başarılı derleme ve çalışma testleri
- Mükerrer kayıt, geçersiz tarih, negatif tutar, NULL, NO_DATA_FOUND ve ZERO_DIVIDE kontrolleri
- İkinci grup üyesinin ayrıntılı otomatik test paketinde 110 başarılı kontrol ve 0 başarısız kontrol
- Test verilerinin geri alınması ve başlangıç verilerinin korunmasına yönelik kontroller

## Proje Dosyaları

| Dosya | İçerik |
| --- | --- |
| `Veritabani.sql` | Veri tabanı kurulumu, örnek veriler, PL/SQL nesneleri ve sorgular |
| `Test_Tum_Grup.sql` | Prosedür, fonksiyon, trigger ve exception testleri |
| `er.pdf` | Oracle SQL Developer Data Modeler ile oluşturulan ER diyagramı |
| Ekran görüntüleri | Kurulum ve test sonuçları |

## Proje Hakkında

Düzce Üniversitesi – Veri Tabanı Tasarımı Uygulamaları dersi kapsamında üç kişilik bir ekip tarafından geliştirilen akademik bir projedir. Grafiksel kullanıcı arayüzü içermez; SQL ve PL/SQL tabanlı veri tabanı geliştirmeye odaklanır.
