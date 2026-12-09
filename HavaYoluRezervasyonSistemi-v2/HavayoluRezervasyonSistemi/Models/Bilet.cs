namespace HavayoluRezervasyonSistemi.Models
{
    /// <summary>
    /// Biletler tablosunun taban sınıfı. Doğrudan nesnesi oluşturulmaz;
    /// EkonomiBilet ve BusinessBilet sınıfları bundan türer.
    /// </summary>
    public abstract class Bilet
    {
        public int BiletId { get; set; }
        public string BiletNo { get; set; } = string.Empty;
        public int RezervasyonId { get; set; }
        public int UcusId { get; set; }
        public int YolcuId { get; set; }
        public string KoltukNo { get; set; } = string.Empty;
        public decimal Fiyat { get; set; }
        public int BagajHakkiKg { get; set; }

        /// <summary>"Ekonomi" veya "Business" (veritabanındaki BiletTuru sütunu).</summary>
        public abstract string BiletTuru { get; }

        // Navigation
        public Rezervasyon? Rezervasyon { get; set; }
        public Yolcu? Yolcu { get; set; }

        // Metot imzaları (Hafta 3'te alt sınıflarda yazılacak)
        public abstract decimal FiyatHesapla(Ucus ucus);
        public abstract int BagajHakkiHesapla();
    }
}
