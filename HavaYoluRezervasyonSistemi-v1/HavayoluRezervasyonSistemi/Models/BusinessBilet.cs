namespace HavayoluRezervasyonSistemi.Models
{
    /// <summary>Business sınıfı bileti.</summary>
    public class BusinessBilet : Bilet
    {
        public override string BiletTuru => "Business";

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
