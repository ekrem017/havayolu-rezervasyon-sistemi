namespace HavayoluRezervasyonSistemi.Models
{
    /// <summary>Ucaklar tablosunun karşılığı.</summary>
    public class Ucak
    {
        public int UcakId { get; set; }
        public string Model { get; set; } = string.Empty;
        public string KuyrukNo { get; set; } = string.Empty;
        public int EkonomiKoltukSayisi { get; set; }
        public int BusinessKoltukSayisi { get; set; }

        /// <summary>Veritabanındaki hesaplanan sütunun karşılığı (Ekonomi + Business).</summary>
        public int ToplamKapasite => EkonomiKoltukSayisi + BusinessKoltukSayisi;

        // Navigation
        public List<Ucus> Ucuslar { get; set; } = new();
    }
}
