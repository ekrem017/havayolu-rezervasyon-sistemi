namespace HavayoluRezervasyonSistemi.Models
{
    /// <summary>Ucuslar tablosunun karşılığı.</summary>
    public class Ucus
    {
        public int UcusId { get; set; }
        public string UcusNo { get; set; } = string.Empty;
        public int UcakId { get; set; }
        public int KalkisHavaalaniId { get; set; }
        public int VarisHavaalaniId { get; set; }
        public DateTime KalkisZamani { get; set; }
        public DateTime VarisZamani { get; set; }
        public decimal EkonomiFiyat { get; set; }
        public decimal BusinessFiyat { get; set; }

        // Navigation
        public Ucak? Ucak { get; set; }
        public Havaalani? KalkisHavaalani { get; set; }
        public Havaalani? VarisHavaalani { get; set; }
        public List<Rezervasyon> Rezervasyonlar { get; set; } = new();

        // Metot imzası (Hafta 3-4'te yazılacak)
        public int BosKoltukSayisi(string biletTuru)
        {
            throw new NotImplementedException();
        }
    }
}
