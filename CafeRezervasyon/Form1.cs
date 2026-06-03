using System;
using System.Data;
using System.Windows.Forms;
using CafeRezervasyon.DAL;
using MySql.Data.MySqlClient;

namespace CafeRezervasyon
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        private void Form1_Load(object sender, EventArgs e)
        {

        }

        private void label2_Click(object sender, EventArgs e)
        {

        }

        private void btnEkle_Click(object sender, EventArgs e)
        {
            try
            {
                var conn = Database.Baglanti();
                conn.Open();

                MySqlCommand cmd = new MySqlCommand("sp_MusteriEkle", conn);
                cmd.CommandType = CommandType.StoredProcedure;

                cmd.Parameters.AddWithValue("@ad", txtAd.Text);
                cmd.Parameters.AddWithValue("@soyad", txtSoyad.Text);
                cmd.Parameters.AddWithValue("@tel", txtTelefon.Text);
                cmd.Parameters.AddWithValue("@mail", txtEmail.Text);

                cmd.ExecuteNonQuery();

                conn.Close();

                MessageBox.Show("Müşteri başarıyla eklendi.");

                txtAd.Clear();
                txtSoyad.Clear();
                txtTelefon.Clear();
                txtEmail.Clear();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void btnListele_Click(object sender, EventArgs e)
        {
            try
            {
                var conn = Database.Baglanti();
                conn.Open();

                MySqlCommand cmd = new MySqlCommand("sp_MusteriListele", conn);
                cmd.CommandType = CommandType.StoredProcedure;

                MySqlDataAdapter da = new MySqlDataAdapter(cmd);

                DataTable dt = new DataTable();
                da.Fill(dt);

                dgvMusteri.DataSource = dt;

                conn.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void dgvMusteri_CellContentClick_1(object sender, DataGridViewCellEventArgs e)
        {

        }
    }
}