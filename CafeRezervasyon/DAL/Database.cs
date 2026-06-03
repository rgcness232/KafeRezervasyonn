using MySql.Data.MySqlClient;

namespace CafeRezervasyon.DAL
{
    public class Database
    {
        public static MySqlConnection Baglanti()
        {
            string conn =
                "server=localhost;database=KafeRezervasyon;uid=root;pwd=200466;";

            return new MySqlConnection(conn);
        }
    }
}