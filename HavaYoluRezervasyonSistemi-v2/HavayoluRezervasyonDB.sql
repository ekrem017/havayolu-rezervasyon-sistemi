/* =====================================================================
   Havayolu Rezervasyon Sistemi - Hafta 1 SQL Server Scripti
   Öğrenci : Ekrem Engin Yavaş (363425008)
   Veritabanı: HavayoluRezervasyonDB
   Not: Script tekrar tekrar çalıştırılabilir (veritabanı varsa silinip yeniden oluşturulur).
        SSMS'te tamamını seçip (Ctrl+A) F5 ile çalıştırın.
   ===================================================================== */

USE master;
GO

IF DB_ID(N'HavayoluRezervasyonDB') IS NOT NULL
BEGIN
    ALTER DATABASE HavayoluRezervasyonDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE HavayoluRezervasyonDB;
END
GO

CREATE DATABASE HavayoluRezervasyonDB;
GO

USE HavayoluRezervasyonDB;
GO

/* ---------------------------------------------------------------------
   1) TABLOLAR (bağımlılık sırasına göre)
   Havaalanlari, Ucaklar, Yolcular -> Ucuslar -> Rezervasyonlar -> Biletler
   --------------------------------------------------------------------- */

CREATE TABLE Havaalanlari
(
    HavaalaniId INT IDENTITY(1,1) NOT NULL,
    IataKodu    CHAR(3)       NOT NULL,
    Ad          NVARCHAR(100) NOT NULL,
    Sehir       NVARCHAR(50)  NOT NULL,
    Ulke        NVARCHAR(50)  NOT NULL,
    CONSTRAINT PK_Havaalanlari PRIMARY KEY (HavaalaniId),
    CONSTRAINT UQ_Havaalanlari_IataKodu UNIQUE (IataKodu),
    CONSTRAINT CK_Havaalanlari_IataKodu CHECK (IataKodu = UPPER(IataKodu) AND IataKodu NOT LIKE '%[^A-Z]%')
);
GO

CREATE TABLE Ucaklar
(
    UcakId              INT IDENTITY(1,1) NOT NULL,
    Model               NVARCHAR(50) NOT NULL,
    KuyrukNo            NVARCHAR(10) NOT NULL,
    EkonomiKoltukSayisi INT          NOT NULL,
    BusinessKoltukSayisi INT         NOT NULL,
    ToplamKapasite      AS (EkonomiKoltukSayisi + BusinessKoltukSayisi) PERSISTED,
    CONSTRAINT PK_Ucaklar PRIMARY KEY (UcakId),
    CONSTRAINT UQ_Ucaklar_KuyrukNo UNIQUE (KuyrukNo),
    CONSTRAINT CK_Ucaklar_Ekonomi CHECK (EkonomiKoltukSayisi >= 0),
    CONSTRAINT CK_Ucaklar_Business CHECK (BusinessKoltukSayisi >= 0),
    CONSTRAINT CK_Ucaklar_Kapasite CHECK (EkonomiKoltukSayisi + BusinessKoltukSayisi > 0)
);
GO

CREATE TABLE Yolcular
(
    YolcuId      INT IDENTITY(1,1) NOT NULL,
    Ad           NVARCHAR(50)  NOT NULL,
    Soyad        NVARCHAR(50)  NOT NULL,
    PasaportNo   NVARCHAR(20)  NOT NULL,
    DogumTarihi  DATE          NOT NULL,
    Telefon      NVARCHAR(20)  NOT NULL,
    Eposta       NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_Yolcular PRIMARY KEY (YolcuId),
    CONSTRAINT UQ_Yolcular_PasaportNo UNIQUE (PasaportNo),
    CONSTRAINT UQ_Yolcular_Eposta UNIQUE (Eposta),
    CONSTRAINT CK_Yolcular_Eposta CHECK (Eposta LIKE '%_@_%._%'),
    CONSTRAINT CK_Yolcular_DogumTarihi CHECK (DogumTarihi >= '1900-01-01')
);
GO

CREATE TABLE Ucuslar
(
    UcusId             INT IDENTITY(1,1) NOT NULL,
    UcusNo             NVARCHAR(10)  NOT NULL,
    UcakId             INT           NOT NULL,
    KalkisHavaalaniId  INT           NOT NULL,
    VarisHavaalaniId   INT           NOT NULL,
    KalkisZamani       DATETIME2(0)  NOT NULL,
    VarisZamani        DATETIME2(0)  NOT NULL,
    EkonomiFiyat       DECIMAL(10,2) NOT NULL,
    BusinessFiyat      DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_Ucuslar PRIMARY KEY (UcusId),
    CONSTRAINT UQ_Ucuslar_UcusNo_Kalkis UNIQUE (UcusNo, KalkisZamani),
    CONSTRAINT FK_Ucuslar_Ucaklar FOREIGN KEY (UcakId) REFERENCES Ucaklar(UcakId),
    CONSTRAINT FK_Ucuslar_KalkisHavaalani FOREIGN KEY (KalkisHavaalaniId) REFERENCES Havaalanlari(HavaalaniId),
    CONSTRAINT FK_Ucuslar_VarisHavaalani FOREIGN KEY (VarisHavaalaniId) REFERENCES Havaalanlari(HavaalaniId),
    CONSTRAINT CK_Ucuslar_FarkliHavaalani CHECK (KalkisHavaalaniId <> VarisHavaalaniId),
    CONSTRAINT CK_Ucuslar_Zaman CHECK (VarisZamani > KalkisZamani),
    CONSTRAINT CK_Ucuslar_EkonomiFiyat CHECK (EkonomiFiyat > 0),
    CONSTRAINT CK_Ucuslar_BusinessFiyat CHECK (BusinessFiyat >= EkonomiFiyat)
);
GO

CREATE TABLE Rezervasyonlar
(
    RezervasyonId      INT IDENTITY(1,1) NOT NULL,
    RezervasyonKodu    CHAR(6)       NOT NULL,
    YolcuId            INT           NOT NULL,
    UcusId             INT           NOT NULL,
    RezervasyonTarihi  DATETIME2(0)  NOT NULL CONSTRAINT DF_Rezervasyonlar_Tarih DEFAULT (SYSDATETIME()),
    Durum              NVARCHAR(10)  NOT NULL CONSTRAINT DF_Rezervasyonlar_Durum DEFAULT (N'Aktif'),
    ToplamTutar        DECIMAL(10,2) NOT NULL CONSTRAINT DF_Rezervasyonlar_Tutar DEFAULT (0),
    CONSTRAINT PK_Rezervasyonlar PRIMARY KEY (RezervasyonId),
    CONSTRAINT UQ_Rezervasyonlar_Kod UNIQUE (RezervasyonKodu),
    -- Biletler tablosundaki bileşik yabancı anahtar için gerekli (bilet ile rezervasyonun uçuşu hep aynı olsun)
    CONSTRAINT UQ_Rezervasyonlar_Id_Ucus UNIQUE (RezervasyonId, UcusId),
    CONSTRAINT FK_Rezervasyonlar_Yolcular FOREIGN KEY (YolcuId) REFERENCES Yolcular(YolcuId),
    CONSTRAINT FK_Rezervasyonlar_Ucuslar FOREIGN KEY (UcusId) REFERENCES Ucuslar(UcusId),
    CONSTRAINT CK_Rezervasyonlar_Durum CHECK (Durum IN (N'Aktif', N'Iptal')),
    CONSTRAINT CK_Rezervasyonlar_Tutar CHECK (ToplamTutar >= 0)
);
GO

CREATE TABLE Biletler
(
    BiletId         INT IDENTITY(1,1) NOT NULL,
    BiletNo         NVARCHAR(12)  NOT NULL,
    RezervasyonId   INT           NOT NULL,
    UcusId          INT           NOT NULL,
    YolcuId         INT           NOT NULL,
    BiletTuru       NVARCHAR(10)  NOT NULL,
    KoltukNo        NVARCHAR(4)   NOT NULL,
    Fiyat           DECIMAL(10,2) NOT NULL,
    BagajHakkiKg    INT           NOT NULL,
    CONSTRAINT PK_Biletler PRIMARY KEY (BiletId),
    CONSTRAINT UQ_Biletler_BiletNo UNIQUE (BiletNo),
    -- Aynı uçuşta aynı koltuk numarası iki bilete verilemez
    CONSTRAINT UQ_Biletler_Ucus_Koltuk UNIQUE (UcusId, KoltukNo),
    -- Aynı yolcu aynı uçuşa iki bilet alamaz
    CONSTRAINT UQ_Biletler_Ucus_Yolcu UNIQUE (UcusId, YolcuId),
    CONSTRAINT FK_Biletler_Rezervasyonlar FOREIGN KEY (RezervasyonId, UcusId)
        REFERENCES Rezervasyonlar(RezervasyonId, UcusId),
    CONSTRAINT FK_Biletler_Yolcular FOREIGN KEY (YolcuId) REFERENCES Yolcular(YolcuId),
    CONSTRAINT CK_Biletler_Tur CHECK (BiletTuru IN (N'Ekonomi', N'Business')),
    CONSTRAINT CK_Biletler_Koltuk CHECK (KoltukNo LIKE '[1-9][A-F]' OR KoltukNo LIKE '[1-9][0-9][A-F]'),
    CONSTRAINT CK_Biletler_Fiyat CHECK (Fiyat > 0),
    CONSTRAINT CK_Biletler_Bagaj CHECK (BagajHakkiKg >= 0)
);
GO

/* ---------------------------------------------------------------------
   2) KAPASİTE KONTROLÜ (trigger)
   Bir uçuştaki Ekonomi/Business bilet sayısı, uçağın ilgili koltuk sayısını aşamaz.
   Bu kontrol Hafta 3-4'te C# tarafında da yapılacaktır (kullanıcıya anlamlı mesaj için).
   --------------------------------------------------------------------- */
CREATE TRIGGER trg_Biletler_KapasiteKontrol
ON Biletler
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT DISTINCT UcusId, BiletTuru FROM inserted) AS i
        INNER JOIN Ucuslar AS u ON u.UcusId = i.UcusId
        INNER JOIN Ucaklar AS a ON a.UcakId = u.UcakId
        WHERE (SELECT COUNT(*) FROM Biletler AS b
               WHERE b.UcusId = i.UcusId AND b.BiletTuru = i.BiletTuru)
              > CASE i.BiletTuru
                    WHEN N'Ekonomi' THEN a.EkonomiKoltukSayisi
                    ELSE a.BusinessKoltukSayisi
                END
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, N'Uçak kapasitesi aşılamaz: bu uçuşta bu sınıf için boş koltuk kalmadı.', 1;
    END
END
GO

/* ---------------------------------------------------------------------
   3) ÖRNEK VERİLER (tüm kişiler/pasaportlar sahtedir)
   Kimlik (IDENTITY) değerleri boş veritabanında 1'den başladığı için
   yabancı anahtar değerleri aşağıdaki sıraya göre yazılmıştır.
   --------------------------------------------------------------------- */

-- Havaalanları (1..7)
INSERT INTO Havaalanlari (IataKodu, Ad, Sehir, Ulke) VALUES
 ('IST', N'İstanbul Havalimanı',            N'İstanbul', N'Türkiye'),   -- 1
 ('SAW', N'Sabiha Gökçen Havalimanı',       N'İstanbul', N'Türkiye'),   -- 2
 ('ESB', N'Ankara Esenboğa Havalimanı',     N'Ankara',   N'Türkiye'),   -- 3
 ('ADB', N'İzmir Adnan Menderes Havalimanı',N'İzmir',    N'Türkiye'),   -- 4
 ('AYT', N'Antalya Havalimanı',             N'Antalya',  N'Türkiye'),   -- 5
 ('TZX', N'Trabzon Havalimanı',             N'Trabzon',  N'Türkiye'),   -- 6
 ('BJV', N'Milas-Bodrum Havalimanı',        N'Muğla',    N'Türkiye');   -- 7

-- Uçaklar (1..4)
INSERT INTO Ucaklar (Model, KuyrukNo, EkonomiKoltukSayisi, BusinessKoltukSayisi) VALUES
 (N'Airbus A320',  'TC-HVA', 150, 12),   -- 1
 (N'Boeing 737-800','TC-HVB', 144, 16),  -- 2
 (N'Airbus A321',  'TC-HVC', 180, 20),   -- 3
 (N'Boeing 737 MAX 8','TC-HVD', 6, 2);   -- 4 (küçük kapasite: kapasite kontrolünü denemek için)

-- Yolcular (1..5)
INSERT INTO Yolcular (Ad, Soyad, PasaportNo, DogumTarihi, Telefon, Eposta) VALUES
 (N'Ahmet',  N'Yılmaz', 'U12345678', '1990-05-14', '05321234567', 'ahmet.yilmaz@example.com'),   -- 1
 (N'Ayşe',   N'Demir',  'U23456789', '1985-11-02', '05339876543', 'ayse.demir@example.com'),     -- 2
 (N'Mehmet', N'Kaya',   'U34567890', '1978-03-27', '05441112233', 'mehmet.kaya@example.com'),    -- 3
 (N'Zeynep', N'Çelik',  'U45678901', '1996-08-09', '05055556677', 'zeynep.celik@example.com'),   -- 4
 (N'Mustafa',N'Şahin',  'U56789012', '2001-01-21', '05367778899', 'mustafa.sahin@example.com');  -- 5

-- Uçuşlar (1..10)  (UcusNo, UcakId, Kalkış, Varış, KalkışZamanı, VarışZamanı, EkoFiyat, BusFiyat)
INSERT INTO Ucuslar (UcusNo, UcakId, KalkisHavaalaniId, VarisHavaalaniId, KalkisZamani, VarisZamani, EkonomiFiyat, BusinessFiyat) VALUES
 ('HV101', 1, 1, 3, '2026-12-20 08:00', '2026-12-20 09:20', 1450.00, 3900.00),  -- 1  IST-ESB
 ('HV102', 1, 3, 1, '2026-12-20 18:30', '2026-12-20 19:50', 1500.00, 4000.00),  -- 2  ESB-IST
 ('HV201', 2, 1, 4, '2026-12-21 07:15', '2026-12-21 08:25', 1350.00, 3600.00),  -- 3  IST-ADB
 ('HV202', 2, 4, 1, '2026-12-21 20:00', '2026-12-21 21:10', 1350.00, 3600.00),  -- 4  ADB-IST
 ('HV301', 3, 2, 5, '2026-12-22 10:00', '2026-12-22 11:30', 1800.00, 4800.00),  -- 5  SAW-AYT
 ('HV302', 3, 5, 2, '2026-12-22 15:00', '2026-12-22 16:30', 1800.00, 4800.00),  -- 6  AYT-SAW
 ('HV401', 1, 1, 6, '2026-12-23 06:45', '2026-12-23 08:35', 1950.00, 5200.00),  -- 7  IST-TZX
 ('HV402', 2, 6, 1, '2026-12-23 12:00', '2026-12-23 13:50', 1950.00, 5200.00),  -- 8  TZX-IST
 ('HV501', 4, 3, 7, '2026-12-24 09:30', '2026-12-24 10:50', 1700.00, 4400.00),  -- 9  ESB-BJV (küçük uçak)
 ('HV601', 3, 4, 5, '2026-12-25 13:00', '2026-12-25 14:00', 1250.00, 3300.00);  -- 10 ADB-AYT

-- Rezervasyonlar (1..6)  (ToplamTutar biletler eklendikten sonra hesaplanacak)
INSERT INTO Rezervasyonlar (RezervasyonKodu, YolcuId, UcusId, RezervasyonTarihi, Durum) VALUES
 ('PNR001', 1, 1, '2026-12-01 10:15', N'Aktif'),   -- 1  Ahmet  -> HV101 (2 bilet: kendisi + eşi)
 ('PNR002', 2, 3, '2026-12-02 14:40', N'Aktif'),   -- 2  Ayşe   -> HV201
 ('PNR003', 3, 5, '2026-12-03 09:05', N'Aktif'),   -- 3  Mehmet -> HV301
 ('PNR004', 1, 2, '2026-12-04 16:20', N'Aktif'),   -- 4  Ahmet  -> HV102 (aynı yolcu, 2. rezervasyon)
 ('PNR005', 4, 1, '2026-12-05 11:00', N'Aktif'),   -- 5  Zeynep -> HV101 (aynı uçuşa 2. rezervasyon)
 ('PNR006', 5, 7, '2026-12-06 08:50', N'Aktif');   -- 6  Mustafa-> HV401

-- Biletler (RezervasyonId, UcusId, YolcuId rezervasyonla uyumlu olmalıdır)
INSERT INTO Biletler (BiletNo, RezervasyonId, UcusId, YolcuId, BiletTuru, KoltukNo, Fiyat, BagajHakkiKg) VALUES
 ('TK2026000001', 1, 1, 1, N'Ekonomi', '12A', 1450.00, 20),
 ('TK2026000002', 1, 1, 2, N'Ekonomi', '12B', 1450.00, 20),   -- Ahmet'in rezervasyonunda 2 bilet (Ayşe de yolcu)
 ('TK2026000003', 2, 3, 2, N'Business', '2C', 3600.00, 40),
 ('TK2026000004', 3, 5, 3, N'Ekonomi', '15D', 1800.00, 20),
 ('TK2026000005', 4, 2, 1, N'Business', '1A', 4000.00, 40),
 ('TK2026000006', 5, 1, 4, N'Business', '1B', 3900.00, 40),
 ('TK2026000007', 6, 7, 5, N'Ekonomi', '20F', 1950.00, 20);

-- Rezervasyon toplam tutarlarını biletlerden hesapla
UPDATE r
SET    r.ToplamTutar = t.Toplam
FROM   Rezervasyonlar AS r
INNER JOIN (SELECT RezervasyonId, SUM(Fiyat) AS Toplam FROM Biletler GROUP BY RezervasyonId) AS t
        ON t.RezervasyonId = r.RezervasyonId;
GO

/* ---------------------------------------------------------------------
   4) KONTROL SORGULARI
   --------------------------------------------------------------------- */
SELECT * FROM Havaalanlari;
SELECT * FROM Ucaklar;
SELECT * FROM Yolcular;
SELECT * FROM Ucuslar;
SELECT * FROM Rezervasyonlar;
SELECT * FROM Biletler;

-- Uçuşlar: kalkış ve varış havaalanı adlarıyla
SELECT u.UcusNo, k.IataKodu AS Kalkis, v.IataKodu AS Varis,
       u.KalkisZamani, u.VarisZamani, a.Model AS Ucak,
       u.EkonomiFiyat, u.BusinessFiyat
FROM Ucuslar u
INNER JOIN Havaalanlari k ON k.HavaalaniId = u.KalkisHavaalaniId
INNER JOIN Havaalanlari v ON v.HavaalaniId = u.VarisHavaalaniId
INNER JOIN Ucaklar a      ON a.UcakId = u.UcakId
ORDER BY u.KalkisZamani;

-- Rezervasyon - yolcu - bilet birleşik görünümü
SELECT r.RezervasyonKodu, y.Ad + N' ' + y.Soyad AS RezervasyonuYapan,
       u.UcusNo, b.BiletNo, b.BiletTuru, b.KoltukNo, b.Fiyat, b.BagajHakkiKg,
       r.ToplamTutar
FROM Rezervasyonlar r
INNER JOIN Yolcular y ON y.YolcuId = r.YolcuId
INNER JOIN Ucuslar u  ON u.UcusId = r.UcusId
INNER JOIN Biletler b ON b.RezervasyonId = r.RezervasyonId
ORDER BY r.RezervasyonKodu, b.KoltukNo;

-- Uçuş doluluk durumu (satılan bilet / uçak kapasitesi)
SELECT u.UcusNo,
       a.ToplamKapasite,
       COUNT(b.BiletId) AS SatilanBilet,
       a.ToplamKapasite - COUNT(b.BiletId) AS BosKoltuk
FROM Ucuslar u
INNER JOIN Ucaklar a ON a.UcakId = u.UcakId
LEFT JOIN Biletler b ON b.UcusId = u.UcusId
GROUP BY u.UcusNo, a.ToplamKapasite
ORDER BY u.UcusNo;
GO

/* ---------------------------------------------------------------------
   5) (İSTEĞE BAĞLI) KISITLARI DENEME - Hata vermesi BEKLENİR.
      Denemek için aşağıdaki sorguların başındaki ve sonundaki yorum işaretlerini kaldırın.
   --------------------------------------------------------------------- */
/*
-- a) Kalkış = Varış olamaz  -> CK_Ucuslar_FarkliHavaalani hatası
INSERT INTO Ucuslar (UcusNo, UcakId, KalkisHavaalaniId, VarisHavaalaniId, KalkisZamani, VarisZamani, EkonomiFiyat, BusinessFiyat)
VALUES ('HV999', 1, 1, 1, '2026-12-30 08:00', '2026-12-30 09:00', 1000, 2000);

-- b) Aynı uçuşta aynı koltuk -> UQ_Biletler_Ucus_Koltuk hatası
INSERT INTO Biletler (BiletNo, RezervasyonId, UcusId, YolcuId, BiletTuru, KoltukNo, Fiyat, BagajHakkiKg)
VALUES ('TK2026000099', 5, 1, 5, N'Business', '1B', 3900, 40);

-- c) Kapasite aşımı (HV501 uçağında yalnızca 2 business koltuğu var) -> trigger hatası
INSERT INTO Rezervasyonlar (RezervasyonKodu, YolcuId, UcusId) VALUES ('PNR900', 1, 9);
INSERT INTO Biletler (BiletNo, RezervasyonId, UcusId, YolcuId, BiletTuru, KoltukNo, Fiyat, BagajHakkiKg) VALUES
 ('TK2026000100', 7, 9, 1, N'Business', '1A', 4400, 40),
 ('TK2026000101', 7, 9, 2, N'Business', '1B', 4400, 40),
 ('TK2026000102', 7, 9, 3, N'Business', '1C', 4400, 40);
*/
