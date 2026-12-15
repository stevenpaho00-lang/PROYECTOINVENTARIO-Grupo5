<%@ Page Language="C#" AutoEventWireup="true" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.Configuration" %>

<script runat="server">

    string Conexion
    {
        get
        {
            return ConfigurationManager.ConnectionStrings["conexionGrupo5"].ConnectionString;
        }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            CargarTecnicos();
        }
    }

    void CargarTecnicos()
    {
        using (SqlConnection con = new SqlConnection(Conexion))
        {
            SqlDataAdapter da = new SqlDataAdapter(
                "SELECT TECNICOID AS ID, NOMBRE AS Nombre, ESPECIALIDAD AS Especialidad FROM TECNICOS ORDER BY TECNICOID", con);

            DataTable dt = new DataTable();
            da.Fill(dt);

            GridView1.DataSource = dt;
            GridView1.DataBind();
        }
    }

    protected void btnagregar_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrWhiteSpace(txtnombre.Text) ||
            string.IsNullOrWhiteSpace(txtEspecialidad.Text))
        {
            lblmensaje.Text = "Complete el nombre y la especialidad.";
            return;
        }

        using (SqlConnection con = new SqlConnection(Conexion))
        {
            SqlCommand cmd = new SqlCommand(
                "INSERT INTO TECNICOS (NOMBRE, ESPECIALIDAD) VALUES (@nombre, @especialidad)", con);

            cmd.Parameters.AddWithValue("@nombre", txtnombre.Text);
            cmd.Parameters.AddWithValue("@especialidad", txtEspecialidad.Text);

            con.Open();
            cmd.ExecuteNonQuery();
        }

        CargarTecnicos();
        Limpiar();
        lblmensaje.Text = "Técnico agregado correctamente.";
    }

    protected void btnborrar_Click(object sender, EventArgs e)
    {
        int id;

        if (!int.TryParse(txtid.Text, out id))
        {
            lblmensaje.Text = "Ingrese un ID válido.";
            return;
        }

        using (SqlConnection con = new SqlConnection(Conexion))
        {
            SqlCommand cmd = new SqlCommand(
                "DELETE FROM TECNICOS WHERE TECNICOID = @id", con);

            cmd.Parameters.AddWithValue("@id", id);

            con.Open();

            int filas = cmd.ExecuteNonQuery();

            lblmensaje.Text = filas > 0
                ? "Técnico eliminado correctamente."
                : "El técnico no existe.";
        }

        CargarTecnicos();
        Limpiar();
    }

    protected void btnmodificar_Click(object sender, EventArgs e)
    {
        int id;

        if (!int.TryParse(txtid.Text, out id))
        {
            lblmensaje.Text = "Ingrese un ID válido.";
            return;
        }

        if (string.IsNullOrWhiteSpace(txtnombre.Text) ||
            string.IsNullOrWhiteSpace(txtEspecialidad.Text))
        {
            lblmensaje.Text = "Complete el nombre y la especialidad.";
            return;
        }

        using (SqlConnection con = new SqlConnection(Conexion))
        {
            SqlCommand cmd = new SqlCommand(
                "UPDATE TECNICOS SET NOMBRE = @nombre, ESPECIALIDAD = @especialidad WHERE TECNICOID = @id", con);

            cmd.Parameters.AddWithValue("@id", id);
            cmd.Parameters.AddWithValue("@nombre", txtnombre.Text);
            cmd.Parameters.AddWithValue("@especialidad", txtEspecialidad.Text);

            con.Open();

            int filas = cmd.ExecuteNonQuery();

            lblmensaje.Text = filas > 0
                ? "Técnico modificado correctamente."
                : "El técnico no existe.";
        }

        CargarTecnicos();
        Limpiar();
    }

    void Limpiar()
    {
        txtid.Text = "";
        txtnombre.Text = "";
        txtEspecialidad.Text = "";
    }

</script>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
    <title>Catálogo de Técnicos</title>
    <link rel="stylesheet" type="text/css" href="/css/Estilos.css?v=2" />
</head>

<body>
    <form id="form1" runat="server">
        <main class="pagina">
            <div class="contenedor">

                <header class="encabezado">
                    <h1>Catálogo de Técnicos</h1>
                    <p>Administra los técnicos y sus especialidades.</p>
                </header>

                <section class="tarjeta">

                    <div class="tabla-contenedor">
                        <asp:GridView
                            runat="server"
                            ID="GridView1"
                            CssClass="grid-productos"
                            HeaderStyle-CssClass="grid-encabezado"
                            RowStyle-CssClass="grid-fila"
                            EmptyDataText="No hay técnicos registrados.">
                        </asp:GridView>
                    </div>

                    <div class="formulario">

                        <div class="campo">
                            <asp:Label
                                ID="lblid"
                                Text="ID del técnico"
                                AssociatedControlID="txtid"
                                runat="server">
                            </asp:Label>

                            <asp:TextBox
                                ID="txtid"
                                runat="server">
                            </asp:TextBox>
                        </div>

                        <div class="campo">
                            <asp:Label
                                ID="lblnombre"
                                Text="Nombre del técnico"
                                AssociatedControlID="txtnombre"
                                runat="server">
                            </asp:Label>

                            <asp:TextBox
                                ID="txtnombre"
                                MaxLength="100"
                                runat="server">
                            </asp:TextBox>
                        </div>

                        <div class="campo">
                            <asp:Label
                                ID="lblEspecialidad"
                                Text="Especialidad"
                                AssociatedControlID="txtEspecialidad"
                                runat="server">
                            </asp:Label>

                            <asp:TextBox
                                ID="txtEspecialidad"
                                MaxLength="100"
                                runat="server">
                            </asp:TextBox>
                        </div>

                    </div>

                    <div class="acciones">

                        <asp:Button
                            ID="btnagregar"
                            CssClass="boton boton-agregar"
                            Text="Agregar"
                            runat="server"
                            OnClick="btnagregar_Click" />

                        <asp:Button
                            ID="btnborrar"
                            CssClass="boton boton-borrar"
                            Text="Borrar"
                            runat="server"
                            OnClick="btnborrar_Click"
                            OnClientClick="return confirm('¿Desea eliminar este técnico?');" />

                        <asp:Button
                            ID="btnmodificar"
                            CssClass="boton boton-modificar"
                            Text="Modificar"
                            runat="server"
                            OnClick="btnmodificar_Click" />

                    </div>

                    <p>
                        <asp:Label ID="lblmensaje" runat="server" />
                    </p>

                    <p>
                        <a href="menu.aspx">Volver al menú</a>
                    </p>

                </section>
            </div>
        </main>
    </form>
</body>
</html>