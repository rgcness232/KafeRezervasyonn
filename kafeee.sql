DROP DATABASE IF EXISTS KafeRezervasyon;
CREATE DATABASE KafeRezervasyon;
USE KafeRezervasyon;

-- ================= TABLES =================

CREATE TABLE Musteri (
    MusteriID INT AUTO_INCREMENT PRIMARY KEY,
    Ad VARCHAR(50) NOT NULL,
    Soyad VARCHAR(50) NOT NULL,
    Telefon VARCHAR(15) UNIQUE,
    Email VARCHAR(100) UNIQUE
);

CREATE TABLE Masa (
    MasaID INT AUTO_INCREMENT PRIMARY KEY,
    MasaNo INT UNIQUE NOT NULL,
    Kapasite INT NOT NULL,
    Durum VARCHAR(20) DEFAULT 'Musait'
);

CREATE TABLE Personel (
    PersonelID INT AUTO_INCREMENT PRIMARY KEY,
    Ad VARCHAR(50),
    Soyad VARCHAR(50),
    Gorev VARCHAR(50)
);

-- ================= REZERVASYON =================

CREATE TABLE Rezervasyon (
    RezervasyonID INT AUTO_INCREMENT PRIMARY KEY,
    MusteriID INT,
    MasaID INT,
    PersonelID INT,
    RezervasyonTarihi DATE,
    RezervasyonSaati TIME,
    KisiSayisi INT,
    Durum VARCHAR(20) DEFAULT 'Aktif',

    FOREIGN KEY (MusteriID) REFERENCES Musteri(MusteriID) ON DELETE CASCADE,
    FOREIGN KEY (MasaID) REFERENCES Masa(MasaID) ON DELETE CASCADE,
    FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID) ON DELETE CASCADE
);

CREATE TABLE Odeme (
    OdemeID INT AUTO_INCREMENT PRIMARY KEY,
    RezervasyonID INT UNIQUE,
    Tutar DECIMAL(10,2),
    OdemeTipi VARCHAR(20),
    OdemeTarihi DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (RezervasyonID) REFERENCES Rezervasyon(RezervasyonID) ON DELETE CASCADE
);

-- ================= SAMPLE DATA =================

-- 10 Farklı Müşteri Ekleniyor
INSERT INTO Musteri (Ad,Soyad,Telefon,Email) VALUES
('Ali','Yılmaz','05551112233','ali@mail.com'),
('Ayşe','Kara','05552223344','ayse@mail.com'),
('Mehmet','Öztürk','05553334455','mehmet@mail.com'),
('Fatma','Demir','05554445566','fatma@mail.com'),
('Can','Kaya','05555556677','can@mail.com'),
('Elif','Çelik','05556667788','elif@mail.com'),
('Ahmet','Şahin','05557778899','ahmet@mail.com'),
('Ceren','Yıldız','05558889900','ceren@mail.com'),
('Burak','Özdemir','05559990011','burak@mail.com'),
('Zehra','Çetin','05550001122','zehra@mail.com');

-- 15 Farklı Masa Ekleniyor (Farklı Kapasitelerde)
INSERT INTO Masa (MasaNo,Kapasite,Durum) VALUES
(1,2,'Musait'),
(2,2,'Musait'),
(3,2,'Musait'),
(4,4,'Musait'),
(5,4,'Musait'),
(6,4,'Musait'),
(7,4,'Musait'),
(8,4,'Musait'),
(9,6,'Musait'),
(10,6,'Musait'),
(11,6,'Musait'),
(12,8,'Musait'),
(13,8,'Musait'),
(14,2,'Musait'),
(15,4,'Musait');

-- 10 Farklı Personel Ekleniyor
INSERT INTO Personel (Ad,Soyad,Gorev) VALUES
('Zeynep','Arslan','Garson'),
('Burak','Şahin','Müdür'),
('Kaan','Yıldırım','Barista'),
('Merve','Polat','Kasiyer'),
('Emre','Güneş','Garson'),
('Ceyda','Tekin','Garson'),
('Kemal','Bulut','Şef'),
('Selin','Aksoy','Barista'),
('Oğuz','Kılıç','Garson'),
('Derya','Gül','Temizlik Görevlisi');

-- 6 Farklı Örnek Rezervasyon Ekleniyor
INSERT INTO Rezervasyon VALUES
(NULL,1,1,1,'2026-06-01','18:00:00',2,'Aktif'),
(NULL,3,5,5,'2026-06-01','19:30:00',4,'Aktif'),
(NULL,5,9,6,'2026-06-02','14:00:00',6,'Aktif'),
(NULL,8,12,1,'2026-06-02','20:00:00',8,'Aktif'),
(NULL,10,2,9,'2026-06-03','10:30:00',2,'Aktif'),
(NULL,2,8,6,'2026-06-04','16:00:00',3,'Aktif');

-- ================= FUNCTIONS =================

DELIMITER //

CREATE FUNCTION fn_ToplamRezervasyon(mid INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE s INT;
    SELECT COUNT(*) INTO s FROM Rezervasyon WHERE MusteriID = mid;
    RETURN s;
END //

CREATE FUNCTION fn_MasaDurum(mid INT)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    DECLARE d VARCHAR(20);
    SELECT Durum INTO d FROM Masa WHERE MasaID = mid;
    RETURN d;
END //

DELIMITER ;

-- ================= TRIGGERS =================

DELIMITER //

CREATE TRIGGER trg_insert
AFTER INSERT ON Rezervasyon
FOR EACH ROW
BEGIN
    UPDATE Masa SET Durum = 'Rezerve' WHERE MasaID = NEW.MasaID;
END //

CREATE TRIGGER trg_delete
AFTER DELETE ON Rezervasyon
FOR EACH ROW
BEGIN
    UPDATE Masa SET Durum = 'Musait' WHERE MasaID = OLD.MasaID;
END //

DELIMITER ;

-- ================= MUSTERI CRUD =================

DELIMITER //

CREATE PROCEDURE sp_MusteriEkle(IN ad VARCHAR(50),IN soyad VARCHAR(50),IN tel VARCHAR(15),IN mail VARCHAR(100))
BEGIN
    INSERT INTO Musteri VALUES(NULL,ad,soyad,tel,mail);
END //

CREATE PROCEDURE sp_MusteriListele()
BEGIN
    SELECT * FROM Musteri;
END //

CREATE PROCEDURE sp_MusteriGuncelle(IN id INT,IN ad VARCHAR(50),IN soyad VARCHAR(50),IN tel VARCHAR(15),IN mail VARCHAR(100))
BEGIN
    UPDATE Musteri
    SET Ad=ad, Soyad=soyad, Telefon=tel, Email=mail
    WHERE MusteriID=id;
END //

CREATE PROCEDURE sp_MusteriSil(IN id INT)
BEGIN
    DELETE FROM Musteri WHERE MusteriID=id;
END //

-- ================= MASA CRUD =================

CREATE PROCEDURE sp_MasaListele()
BEGIN
    SELECT * FROM Masa;
END //

-- ================= PERSONEL CRUD =================

CREATE PROCEDURE sp_PersonelListele()
BEGIN
    SELECT * FROM Personel;
END //

-- ================= REZERVASYON (FIXED LISTELE) =================

CREATE PROCEDURE sp_RezervasyonListele()
BEGIN
    SELECT 
        r.RezervasyonID,
        m.Ad AS Musteri,
        ma.MasaNo,
        p.Ad AS Personel,
        r.RezervasyonTarihi,
        r.RezervasyonSaati,
        r.KisiSayisi,
        r.Durum
    FROM Rezervasyon r
    INNER JOIN Musteri m ON r.MusteriID = m.MusteriID
    INNER JOIN Masa ma ON r.MasaID = ma.MasaID
    INNER JOIN Personel p ON r.PersonelID = p.PersonelID;
END //

CREATE PROCEDURE sp_RezervasyonEkle(IN mid INT,IN masid INT,IN pid INT,IN tarih DATE,IN saat TIME,IN kisi INT)
BEGIN
    INSERT INTO Rezervasyon VALUES(NULL,mid,masid,pid,tarih,saat,kisi,'Aktif');
END //

CREATE PROCEDURE sp_RezervasyonSil(IN id INT)
BEGIN
    DELETE FROM Rezervasyon WHERE RezervasyonID = id;
END //

DELIMITER ;