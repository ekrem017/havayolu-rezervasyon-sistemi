namespace HavayoluRezervasyonSistemi.Models
{
    /// <summary>Havaalanlari tablosunun karşılığı.</summary>
    public class Havaalani
    {
        public int HavaalaniId { get; set; }
        public string IataKodu { get; set; } = string.Empty;
        public string Ad { get; set; } = string.Empty;
        public string Sehir { get; set; } = string.Empty;
        public string Ulke { get; set; } = string.Empty;
    }
}
