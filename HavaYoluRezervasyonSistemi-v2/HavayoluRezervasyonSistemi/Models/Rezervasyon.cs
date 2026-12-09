namespace HavayoluRezervasyonSistemi.Models
{
    /// <summary>Rezervasyonlar tablosunun karşılığı.</summary>
    public class Rezervasyon
    {
        public int RezervasyonId { get; set; }
        public string RezervasyonKodu { get; set; } = string.Empty;
        public int YolcuId { get; set; }
        public int UcusId { get; set; }
        public DateTime RezervasyonTarihi { get; set; }
        public string Durum { get; set; } = "Aktif";   // "Aktif" veya "Iptal"
        public decimal ToplamTutar { get; set; }

        // Navigation
        public Yolcu? Yolcu { get; set; }
        public Ucus? Ucus { get; set; }
        public List<Bilet> Biletler { get; set; } = new();

        // Metot imzası (sonraki haftalarda yazılacak)
        public decimal ToplamTutarHesapla()
        {
            throw new NotImplementedException();
        }
    }
}
