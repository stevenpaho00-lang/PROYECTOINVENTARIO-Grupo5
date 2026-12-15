<%@ Page Language="C#" AutoEventWireup="true" ResponseEncoding="utf-8" %>S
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
            CargarUsuarios();
            CargarEquipos();
            Refrescar();
            txtFecha.Text = DateTime.Today.ToString("yyyy-MM-dd");
        }
    }

    void CargarUsuarios()
    {
        using (var c = new SqlConnection(Conexion))
        {
            var a = new SqlDataAdapter(
                "SELECT USUARIOID, NOMBRE FROM USUARIOS ORDER BY NOMBRE", c);

            var d = new DataTable();
            a.Fill(d);

            ddlUsuario.DataSource = d;
            ddlUsuario.DataTextField = "NOMBRE";
            ddlUsuario.DataValueField = "USUARIOID";
            ddlUsuario.DataBind();

            ddlUsuario.Items.Insert(0,
                new System.Web.UI.WebControls.ListItem("Seleccione un cliente", ""));
        }
    }

    void CargarEquipos()
    {
        ddlEquipo.Items.Clear();

        int usuario;

        if (int.TryParse(ddlUsuario.SelectedValue, out usuario))
        {
            using (var c = new SqlConnection(Conexion))
            {
                var a = new SqlDataAdapter(
                    "SELECT EQUIPOID, MODELO FROM EQUIPOS WHERE USUARIOID=@Usuario", c);

                a.SelectCommand.Parameters.Add("@Usuario", SqlDbType.Int).Value = usuario;

                var d = new DataTable();
                a.Fill(d);

                ddlEquipo.DataSource = d;
                ddlEquipo.DataTextField = "MODELO";
                ddlEquipo.DataValueField = "EQUIPOID";
                ddlEquipo.DataBind();
            }
        }

        ddlEquipo.Items.Insert(0,
            new System.Web.UI.WebControls.ListItem("Seleccione un equipo", ""));
    }

    protected void CambiarUsuario(object sender, EventArgs e)
    {
        CargarEquipos();
    }

    void Refrescar()
    {
        using (var c = new SqlConnection(Conexion))
        {
            var a = new SqlDataAdapter(
                @"SELECT R.REPARACIONID AS ID,
                U.NOMBRE AS Cliente,
                E.MODELO AS Equipo,
                CONVERT(VARCHAR(10), R.FECHASOLICITUD, 23) AS Fecha,
                R.ESTADO AS Estado
                FROM REPARACIONES R
                INNER JOIN EQUIPOS E ON R.EQUIPOID=E.EQUIPOID
                INNER JOIN USUARIOS U ON E.USUARIOID=U.USUARIOID
                ORDER BY R.REPARACIONID", c);

            var d = new DataTable();
            a.Fill(d);

            GridView1.DataSource = d;
            GridView1.DataBind();
        }
    }

    protected void Agregar(object sender, EventArgs e)
    {
        Guardar(0);
    }

    protected void Borrar(object sender, EventArgs e)
    {
        Guardar(1);
    }

    protected void Modificar(object sender, EventArgs e)
    {
        Guardar(2);
    }

    void Guardar(int op)
    {
        try
        {
            using (var c = new SqlConnection(Conexion))
            using (var cmd = c.CreateCommand())
            {
                if (op == 0)
                    cmd.CommandText = @"INSERT INTO REPARACIONES
                    (EQUIPOID, FECHASOLICITUD, ESTADO)
                    SELECT EQUIPOID, @Fecha, 'PENDIENTE'
                    FROM EQUIPOS
                    WHERE EQUIPOID=@Equipo AND USUARIOID=@Usuario";

                if (op == 1)
                    cmd.CommandText = "DELETE FROM REPARACIONES WHERE REPARACIONID=@ID";

                if (op == 2)
                    cmd.CommandText = @"UPDATE REPARACIONES
                    SET EQUIPOID=@Equipo,
                    FECHASOLICITUD=@Fecha,
                    ESTADO=@Estado
                    WHERE REPARACIONID=@ID
                    AND EXISTS (SELECT 1 FROM EQUIPOS
                    WHERE EQUIPOID=@Equipo AND USUARIOID=@Usuario)";

                if (op != 0)
                {
                    int id;

                    if (!int.TryParse(txtID.Text, out id) || id <= 0)
                        throw new ArgumentException("Ingrese un ID válido.");

                    cmd.Parameters.Add("@ID", SqlDbType.Int).Value = id;
                }

                if (op != 1)
                {
                    int equipo;
                    int usuario;
                    DateTime fecha;

                    if (!int.TryParse(ddlUsuario.SelectedValue, out usuario))
                        throw new ArgumentException("Seleccione un cliente.");

                    if (!int.TryParse(ddlEquipo.SelectedValue, out equipo))
                        throw new ArgumentException("Seleccione un equipo.");

                    if (!DateTime.TryParseExact(txtFecha.Text,
                        "yyyy-MM-dd",
                        System.Globalization.CultureInfo.InvariantCulture,
                        System.Globalization.DateTimeStyles.None,
                        out fecha) || fecha < new DateTime(1753, 1, 1))
                        throw new ArgumentException("Seleccione una fecha válida.");

                    cmd.Parameters.Add("@Usuario", SqlDbType.Int).Value = usuario;
                    cmd.Parameters.Add("@Equipo", SqlDbType.Int).Value = equipo;
                    cmd.Parameters.Add("@Fecha", SqlDbType.DateTime).Value = fecha;
                    cmd.Parameters.Add("@Estado", SqlDbType.NVarChar, 20).Value =
                        ddlEstado.SelectedValue;
                }

                c.Open();

                int filas = cmd.ExecuteNonQuery();

                mensaje.Text = filas > 0
                    ? "Operación realizada correctamente."
                    : "No se encontró el registro o el equipo no pertenece al cliente.";
            }

            Refrescar();
        }
        catch (ArgumentException ex)
        {
            mensaje.Text = Server.HtmlEncode(ex.Message);
        }
        catch (SqlException ex)
        {
            mensaje.Text = ex.Number == 547
                ? "El registro tiene información relacionada."
                : "No se pudo completar la operación.";
        }
    }

</script>

<!DOCTYPE html>
<html lang="es">
<head runat="server">
    <meta charset="utf-8" />
    <title>Gestión de pedidos</title>
    <link rel="stylesheet" href="css/Estilos.css?v=2" />
</head>

<body>
<form id="form1" runat="server">

<main class="pagina">
<div class="contenedor">

    <header class="encabezado">
        <h1>Gestión de pedidos</h1>
        <p>Administra los pedidos de los clientes.</p>
    </header>

    <section class="tarjeta">

        <div class="tabla-contenedor">
            <asp:GridView ID="GridView1" runat="server"
                CssClass="grid-productos"
                HeaderStyle-CssClass="grid-encabezado"
                RowStyle-CssClass="grid-fila" />
        </div>

        <div class="formulario">

            <div class="campo">
                <asp:Label runat="server"
                    AssociatedControlID="txtID"
                    Text="ID del pedido" />
                <asp:TextBox ID="txtID" runat="server" />
            </div>

            <div class="campo">
                <asp:Label runat="server"
                    AssociatedControlID="ddlUsuario"
                    Text="Cliente" />
                <asp:DropDownList ID="ddlUsuario"
                    runat="server"
                    AutoPostBack="true"
                    OnSelectedIndexChanged="CambiarUsuario" />
            </div>

            <div class="campo">
                <asp:Label runat="server"
                    AssociatedControlID="ddlEquipo"
                    Text="Equipo" />
                <asp:DropDownList ID="ddlEquipo" runat="server" />
            </div>

            <div class="campo">
                <asp:Label runat="server"
                    AssociatedControlID="txtFecha"
                    Text="Fecha de solicitud" />
                <asp:TextBox ID="txtFecha"
                    runat="server" TextMode="Date" />
            </div>

            <div class="campo">
                <asp:Label runat="server"
                    AssociatedControlID="ddlEstado"
                    Text="Estado" />
                <asp:DropDownList ID="ddlEstado" runat="server">
                    <asp:ListItem>PENDIENTE</asp:ListItem>
                    <asp:ListItem>EN PROCESO</asp:ListItem>
                    <asp:ListItem>COMPLETADO</asp:ListItem>
                </asp:DropDownList>
            </div>

        </div>

        <div class="acciones">

            <asp:Button ID="btnAgregar" runat="server"
                CssClass="boton boton-agregar"
                Text="Agregar" OnClick="Agregar" />

            <asp:Button ID="btnBorrar" runat="server"
                CssClass="boton boton-borrar"
                Text="Borrar" OnClick="Borrar"
                OnClientClick="return confirm('¿Borrar este pedido?');" />

            <asp:Button ID="btnModificar" runat="server"
                CssClass="boton boton-modificar"
                Text="Modificar" OnClick="Modificar" />

        </div>

        <asp:Label ID="mensaje" runat="server"
            EnableViewState="false" />

        <p><a href="menu.aspx">Volver al menú</a></p>

    </section>

</div>
</main>

</form>
</body>
</html>