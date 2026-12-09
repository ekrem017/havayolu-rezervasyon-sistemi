using System.Data;
using Microsoft.Data.SqlClient;

namespace HavayoluRezervasyonSistemi.Data
{
    /// <summary>
    /// SQL Server ile konuşan tek sınıf. Diğer sınıflar ve formlar veritabanına
    /// doğrudan değil, bu sınıf üzerinden ulaşacak.
    /// </summary>
    public class VeriTabani
    {
        // Sunucu adını (Server=...) SSMS'te bağlanırken yazdığın adla aynı yap.
        // Örnekler: localhost   .\SQLEXPRESS   (localdb)\MSSQLLocalDB
        private readonly string baglantiDizesi =
            "Server=DESKTOP-08O3ESQ\\SQLEXPRESS;" +
            "Database=HavayoluRezervasyonDB;" +
            "Trusted_Connection=True;" +
            "TrustServerCertificate=True;";

        /// <summary>
        /// SELECT sorguları için. Sonucu DataTable (satır-sütun tablosu) olarak döner;
        /// DataGridView'e doğrudan verilebilir.
        /// </summary>
        public DataTable ExecuteQuery(string sql, params SqlParameter[] parametreler)
        {
            using SqlConnection baglanti = new SqlConnection(baglantiDizesi);
            using SqlCommand komut = new SqlCommand(sql, baglanti);

            if (parametreler != null)
            {
                komut.Parameters.AddRange(parametreler);
            }

            DataTable tablo = new DataTable();
            using SqlDataAdapter adaptor = new SqlDataAdapter(komut);
            adaptor.Fill(tablo);   // bağlantıyı kendisi açar, doldurur, kapatır
            return tablo;
        }

        /// <summary>
        /// INSERT, UPDATE, DELETE için. Etkilenen satır sayısını döner.
        /// </summary>
        public int ExecuteNonQuery(string sql, params SqlParameter[] parametreler)
        {
            using SqlConnection baglanti = new SqlConnection(baglantiDizesi);
            using SqlCommand komut = new SqlCommand(sql, baglanti);

            if (parametreler != null)
            {
                komut.Parameters.AddRange(parametreler);
            }

            baglanti.Open();
            return komut.ExecuteNonQuery();
        }
    }
}