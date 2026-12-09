namespace HavayoluRezervasyonSistemi.Models
{
    /// <summary>Yolcular tablosunun karşılığı.</summary>
    public class Yolcu
    {
        public int YolcuId { get; set; }
        public string Ad { get; set; } = string.Empty;
        public string Soyad { get; set; } = string.Empty;
        public string PasaportNo { get; set; } = string.Empty;
        public DateTime DogumTarihi { get; set; }
        public string Telefon { get; set; } = string.Empty;
        public string Eposta { get; set; } = string.Empty;

        // Navigation
        public List<Rezervasyon> Rezervasyonlar { get; set; } = new();
    }
}
