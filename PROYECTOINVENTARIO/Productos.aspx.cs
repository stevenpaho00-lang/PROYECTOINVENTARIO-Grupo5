using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace PROYECTOINVENTARIO
{
    public partial class Productos : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            LlenarGrid();
        }

        protected void LlenarGrid()
        {
            string constr = ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
            using (SqlConnection con = new SqlConnection(constr))
            {
                using (SqlCommand cmd = new SqlCommand("SELECT *  FROM Producto"))
                {
                    using (SqlDataAdapter sda = new SqlDataAdapter())
                    {
                        cmd.Connection = con;
                        sda.SelectCommand = cmd;
                        using (DataTable dt = new DataTable())
                        {
                            sda.Fill(dt);
                            GridView1.DataSource = dt;
                            GridView1.DataBind();
                        }
                    }
                }
            }
        }

        protected void btnagregar_Click(object sender, EventArgs e)
        {

            try
            {
                String s = System.Configuration.ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
                SqlConnection conexion = new SqlConnection(s);
                conexion.Open();
                SqlCommand comando = new SqlCommand("INSERT INTO Producto VALUES('" + txtnombre.Text + "', '" + txttipo.Text + "')", conexion);
                comando.ExecuteNonQuery();
                conexion.Close();
                txtnombre.Text = "";
                txttipo.Text = "";
                txtid.Focus();
                txtid.Text = "";
                LlenarGrid();
            }
            catch (Exception)
            {

              
            }
            
        }

        protected void btnborrar_Click(object sender, EventArgs e)
        {

            try
            {
                String s = System.Configuration.ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
                SqlConnection conexion = new SqlConnection(s);
                conexion.Open();
                SqlCommand comando = new SqlCommand("DELETE FROM Producto WHERE CODIGO = " + txtid.Text, conexion);
                comando.ExecuteNonQuery();
                conexion.Close();
                LlenarGrid();
            }
            catch (Exception)
            {

            }
           
        }

        protected void btnmodificar_Click(object sender, EventArgs e)
        {
            try
            {
                String s = System.Configuration.ConfigurationManager.ConnectionStrings["conexion"].ConnectionString;
                SqlConnection conexion = new SqlConnection(s);
                conexion.Open();
                SqlCommand comando = new SqlCommand("UPDATE Producto SET NOMBRE = '" + txtnombre.Text + "', TIPO = '" + txttipo.Text + "' WHERE CODIGO = " + txtid.Text, conexion);
                comando.ExecuteNonQuery();
                conexion.Close();
                LlenarGrid();
            }
            catch (Exception)
            {

            }
            
        }
    }
}