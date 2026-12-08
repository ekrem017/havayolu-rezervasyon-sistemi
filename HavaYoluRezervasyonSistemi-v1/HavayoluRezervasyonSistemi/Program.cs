namespace HavayoluRezervasyonSistemi
{
    internal static class Program
    {
        /// <summary>
        /// Uygulamanın giriş noktası.
        /// Hafta 1: Sadece boş bir pencere açılır. Gerçek formlar sonraki haftalarda Forms klasörüne eklenecek.
        /// </summary>
        [STAThread]
        static void Main()
        {
            ApplicationConfiguration.Initialize();
            Application.Run(new Form { Text = "Havayolu Rezervasyon Sistemi" });
        }
    }
}
