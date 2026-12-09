namespace HavayoluRezervasyonSistemi.Models
{
    /// <summary>Ekonomi sınıfı bileti.</summary>
    public class EkonomiBilet : Bilet
    {
        public override string BiletTuru => "Ekonomi";

        public override decimal FiyatHesapla(Ucus ucus)
        {
            throw new NotImplementedException();   // Hafta 3
        }

        public override int BagajHakkiHesapla()
        {
            throw new NotImplementedException();   // Hafta 3
        }
    }
}
