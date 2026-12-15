
<%@ Page Language="C#" AutoEventWireup="true" ResponseEncoding="utf-8" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.Configuration" %>

<script runat="server">

    string Conexion
    {
        get
        {
            return ConfigurationManager.ConnectionStrings[
                "conexionGrupo5"].ConnectionString;
        }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            CargarUsuarios();
            CargarEquipos();
        }
    }

    void CargarUsuarios()
    {
        using (SqlConnection cn = new SqlConnection(Conexion))
        {
            SqlDataAdapter da = new SqlDataAdapter(
                "SELECT USUARIOID, NOMBRE FROM USUARIOS ORDER BY NOMBRE", cn);

            DataTable dt = new DataTable();
            da.Fill(dt);

            ddlUsuario.DataSource = dt;
            ddlUsuario.DataTextField = "NOMBRE";
            ddlUsuario.DataValueField = "USUARIOID";
            ddlUsuario.DataBind();

            ddlUsuario.Items.Insert(0,
                new System.Web.UI.WebControls.ListItem(
                    "Seleccione un propietario", ""));
        }
    }

    void CargarEquipos()
    {
        using (SqlConnection cn = new SqlConnection(Conexion))
        {
            SqlDataAdapter da = new SqlDataAdapter(
                @"SELECT E.EQUIPOID AS ID,
                E.TIPOEQUIPO AS Tipo,
                E.MODELO AS Modelo,
                U.NOMBRE AS Propietario
                FROM EQUIPOS E
                INNER JOIN USUARIOS U
                ON E.USUARIOID = U.USUARIOID
                ORDER BY E.EQUIPOID", cn);

            DataTable dt = new DataTable();
            da.Fill(dt);

            GridView1.DataSource = dt;
            GridView1.DataBind();
        }
    }

    protected void Agregar(object sender, EventArgs e)
    {
        Ejecutar(
            "INSERT INTO EQUIPOS (TIPOEQUIPO, MODELO, USUARIOID) VALUES (@Tipo, @Modelo, @Usuario)",
            false, true);
    }

    protected void Modificar(object sender, EventArgs e)
    {
        Ejecutar(
            "UPDATE EQUIPOS SET TIPOEQUIPO=@Tipo, MODELO=@Modelo, USUARIOID=@Usuario WHERE EQUIPOID=@ID",
            true, true);
    }

    protected void Eliminar(object sender, EventArgs e)
    {
        Ejecutar(
            "DELETE FROM EQUIPOS WHERE EQUIPOID=@ID",
            true, false);
    }

    void Ejecutar(string sql, bool requiereID, bool requiereDatos)
    {
        int id = 0;
        int usuario = 0;

        if (requiereID &&
            (!int.TryParse(txtID.Text, out id) || id <= 0))
        {
            lblMensaje.Text = "Ingrese un ID válido.";
            return;
        }

        if (requiereDatos &&
            (string.IsNullOrWhiteSpace(txtTipo.Text) ||
             string.IsNullOrWhiteSpace(txtModelo.Text) ||
             !int.TryParse(ddlUsuario.SelectedValue, out usuario)))
        {
            lblMensaje.Text = "Complete todos los datos.";
            return;
        }

        if (requiereDatos &&
            (txtTipo.Text.Trim().Length > 30 ||
             txtModelo.Text.Trim().Length > 50))
        {
            lblMensaje.Text = "Revise la longitud de los datos.";
            return;
        }

        try
        {
            using (SqlConnection cn = new SqlConnection(Conexion))
            using (SqlCommand cmd = new SqlCommand(sql, cn))
            {
                if (requiereID)
                {
                    cmd.Parameters.Add("@ID", SqlDbType.Int).Value = id;
                }

                if (requiereDatos)
                {
                    cmd.Parameters.Add("@Tipo", SqlDbType.NVarChar, 30).Value =
                        txtTipo.Text.Trim();

                    cmd.Parameters.Add("@Modelo", SqlDbType.NVarChar, 50).Value =
                        txtModelo.Text.Trim();

                    cmd.Parameters.Add("@Usuario", SqlDbType.Int).Value =
                        usuario;
                }

                cn.Open();

                int filas = cmd.ExecuteNonQuery();

                if (filas > 0)
                {
                    lblMensaje.Text = "Operación realizada correctamente.";

                    txtID.Text = "";
                    txtTipo.Text = "";
                    txtModelo.Text = "";
                    ddlUsuario.SelectedIndex = 0;
                }
                else
                {
                    lblMensaje.Text = "No se encontró el equipo.";
                }
            }

            CargarEquipos();
        }
        catch (SqlException ex)
        {
            lblMensaje.Text = ex.Number == 547
                ? "No se puede completar la operación porque existen registros relacionados."
                : "No se pudo completar la operación.";
        }
    }

</script>

<!DOCTYPE html>
<html lang="es">

<head runat="server">
    <meta charset="utf-8" />
    <title>Catálogo de Equipos</title>
    <link rel="stylesheet" href="css/Estilos.css?v=2" />
</head>

<body>

<form id="form1" runat="server">

<main class="pagina">
<div class="contenedor">

    <header class="encabezado">

        <h1>Catálogo de Equipos</h1>

        <p>Registra y administra los equipos de los clientes.</p>

    </header>

    <section class="tarjeta">

        <div class="tabla-contenedor">

            <asp:GridView ID="GridView1" runat="server"
                AutoGenerateColumns="true"
                CssClass="grid-productos"
                HeaderStyle-CssClass="grid-encabezado"
                RowStyle-CssClass="grid-fila" />

        </div>

        <div class="formulario">

            <div class="campo">

                <asp:Label runat="server"
                    AssociatedControlID="txtID"
                    Text="ID del equipo" />

                <asp:TextBox ID="txtID" runat="server"
                    TextMode="Number" />

            </div>

            <div class="campo">

                <asp:Label runat="server"
                    AssociatedControlID="txtTipo"
                    Text="Tipo de equipo" />

                <asp:TextBox ID="txtTipo" runat="server"
                    MaxLength="30"
                    placeholder="Ejemplo: Laptop" />

            </div>

            <div class="campo">

                <asp:Label runat="server"
                    AssociatedControlID="txtModelo"
                    Text="Modelo" />

                <asp:TextBox ID="txtModelo" runat="server"
                    MaxLength="50"
                    placeholder="Ejemplo: HP 250 G9" />

            </div>

            <div class="campo">

                <asp:Label runat="server"
                    AssociatedControlID="ddlUsuario"
                    Text="Propietario" />

                <asp:DropDownList ID="ddlUsuario"
                    runat="server" />

            </div>

        </div>

        <div class="acciones">

            <asp:Button ID="btnAgregar" runat="server"
                CssClass="boton boton-agregar"
                Text="Agregar equipo"
                OnClick="Agregar" />

            <asp:Button ID="btnModificar" runat="server"
                CssClass="boton boton-modificar"
                Text="Modificar equipo"
                OnClick="Modificar" />

            <asp:Button ID="btnEliminar" runat="server"
                CssClass="boton boton-borrar"
                Text="Eliminar equipo"
                OnClick="Eliminar"
                OnClientClick="return confirm('¿Desea eliminar este equipo?');" />

        </div>

        <p>
            <asp:Label ID="lblMensaje" runat="server"
                EnableViewState="false" />
        </p>

        <p><a href="menu.aspx">Volver al menú</a></p>

    </section>

</div>
</main>

</form>

</body>
</html>
