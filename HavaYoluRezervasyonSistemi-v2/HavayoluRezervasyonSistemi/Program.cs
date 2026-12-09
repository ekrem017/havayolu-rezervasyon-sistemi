using System.Data;
using Microsoft.Data.SqlClient;
using HavayoluRezervasyonSistemi.Data;

namespace HavayoluRezervasyonSistemi
{
    internal static class Program
    {
        [STAThread]
        static void Main()
        {
            ApplicationConfiguration.Initialize();


            Application.Run(new Form { Text = "Havayolu Rezervasyon Sistemi" });
        }
    }
}