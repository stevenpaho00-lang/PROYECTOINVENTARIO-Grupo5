<%@ Page Language="C#" AutoEventWireup="true" ResponseEncoding="utf-8" %>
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
            Refrescar();
        }
    }

    void CargarTecnicos()
    {
        using (var con = new SqlConnection(Conexion))
        {
            var da = new SqlDataAdapter(
                "SELECT TECNICOID, NOMBRE FROM TECNICOS ORDER BY NOMBRE", con);

            var dt = new DataTable();
            da.Fill(dt);

            ddlTecnico.DataSource = dt;
            ddlTecnico.DataTextField = "NOMBRE";
            ddlTecnico.DataValueField = "TECNICOID";
            ddlTecnico.DataBind();

            ddlTecnico.Items.Insert(0,
                new System.Web.UI.WebControls.ListItem("Seleccione un técnico", ""));
        }
    }

    void Refrescar()
    {
        using (var con = new SqlConnection(Conexion))
        {
            var da = new SqlDataAdapter(@"
                SELECT R.REPARACIONID AS ID,
                       U.NOMBRE AS Cliente,
                       E.MODELO AS Equipo,
                       ISNULL(T.NOMBRE, 'Sin asignar') AS Tecnico,
                       CONVERT(VARCHAR(10), R.FECHASOLICITUD, 23) AS Fecha,
                       R.ESTADO AS Estado
                FROM REPARACIONES R
                INNER JOIN EQUIPOS E ON R.EQUIPOID = E.EQUIPOID
                INNER JOIN USUARIOS U ON E.USUARIOID = U.USUARIOID
                OUTER APPLY (
                    SELECT TOP 1 TECNICOID
                    FROM ASIGNACIONES
                    WHERE REPARACIONID = R.REPARACIONID
                    ORDER BY FECHAASIGNACION DESC, ASIGNACIONID DESC
                ) A
                LEFT JOIN TECNICOS T ON A.TECNICOID = T.TECNICOID
                ORDER BY R.REPARACIONID", con);

            var dt = new DataTable();
            da.Fill(dt);

            GridView1.DataSource = dt;
            GridView1.DataBind();
        }
    }

    protected void Agregar(object sender, EventArgs e)
    {
        Response.Redirect("Pedidos.aspx");
    }

    protected void Borrar(object sender, EventArgs e)
    {
        int id;

        if (!int.TryParse(txtID.Text, out id) || id <= 0)
        {
            mensaje.Text = "Ingrese el ID de la reparación que desea borrar.";
            return;
        }

        try
        {
            using (var con = new SqlConnection(Conexion))
            using (var cmd = con.CreateCommand())
            {
                cmd.CommandText = @"
                    DELETE FROM REPARACIONES
                    WHERE REPARACIONID = @id
                    AND NOT EXISTS (
                        SELECT 1 FROM ASIGNACIONES
                        WHERE REPARACIONID = @id
                    )
                    AND NOT EXISTS (
                        SELECT 1 FROM DETALLESREPARACION
                        WHERE REPARACIONID = @id
                    )";

                cmd.Parameters.Add("@id", SqlDbType.Int).Value = id;

                con.Open();

                int resultado = cmd.ExecuteNonQuery();

                if (resultado > 0)
                {
                    mensaje.Text = "Reparación eliminada correctamente.";
                    txtID.Text = "";
                }
                else
                {
                    mensaje.Text = "La reparación no existe o tiene asignaciones o detalles relacionados.";
                }
            }

            Refrescar();
        }
        catch (SqlException)
        {
            mensaje.Text = "No se pudo eliminar la reparación.";
        }
    }

    protected void Asignar(object sender, EventArgs e)
    {
        int id;
        int tecnico;

        if (!int.TryParse(txtID.Text, out id) || id <= 0)
        {
            mensaje.Text = "Ingrese el ID de la reparación.";
            return;
        }

        if (!int.TryParse(ddlTecnico.SelectedValue, out tecnico))
        {
            mensaje.Text = "Seleccione un técnico.";
            return;
        }

        try
        {
            using (var con = new SqlConnection(Conexion))
            using (var cmd = con.CreateCommand())
            {
                cmd.CommandText = @"
                    INSERT INTO ASIGNACIONES
                    (REPARACIONID, TECNICOID, FECHAASIGNACION)
                    VALUES (@id, @tecnico, GETDATE())";

                cmd.Parameters.Add("@id", SqlDbType.Int).Value = id;
                cmd.Parameters.Add("@tecnico", SqlDbType.Int).Value = tecnico;

                con.Open();
                cmd.ExecuteNonQuery();
            }

            mensaje.Text = "Técnico asignado correctamente.";
            Refrescar();
        }
        catch (SqlException)
        {
            mensaje.Text = "No se pudo asignar el técnico. Revise el ID.";
        }
    }

    protected void Actualizar(object sender, EventArgs e)
    {
        int id;

        if (!int.TryParse(txtID.Text, out id) || id <= 0)
        {
            mensaje.Text = "Ingrese el ID de la reparación.";
            return;
        }

        try
        {
            using (var con = new SqlConnection(Conexion))
            using (var cmd = con.CreateCommand())
            {
                cmd.CommandText = @"
                    UPDATE REPARACIONES
                    SET ESTADO = @estado
                    WHERE REPARACIONID = @id";

                cmd.Parameters.Add("@id", SqlDbType.Int).Value = id;

                cmd.Parameters.Add("@estado", SqlDbType.NVarChar, 20).Value =
                    ddlEstado.SelectedValue;

                con.Open();

                mensaje.Text = cmd.ExecuteNonQuery() > 0
                    ? "Estado actualizado correctamente."
                    : "No se encontró la reparación.";
            }

            Refrescar();
        }
        catch (SqlException)
        {
            mensaje.Text = "No se pudo actualizar la reparación.";
        }
    }

</script>

<!DOCTYPE html>
<html lang="es">
<head runat="server">
    <meta charset="utf-8" />
    <title>Gestión de reparaciones</title>
    <link rel="stylesheet" href="css/Estilos.css?v=2" />
</head>

<body>
<form id="form1" runat="server">

<main class="pagina">
<div class="contenedor">

    <header class="encabezado">
        <h1>Gestión de reparaciones</h1>
        <p>Agrega reparaciones, asigna técnicos y administra las solicitudes de los clientes.</p>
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
                    Text="ID de reparación" />

                <asp:TextBox ID="txtID"
                    runat="server" TextMode="Number" />
            </div>

            <div class="campo">
                <asp:Label runat="server"
                    AssociatedControlID="ddlTecnico"
                    Text="Técnico" />

                <asp:DropDownList ID="ddlTecnico"
                    runat="server" />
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
                Text="Agregar reparación"
                OnClick="Agregar"
                CausesValidation="false" />

            <asp:Button ID="btnBorrar" runat="server"
                CssClass="boton boton-borrar"
                Text="Borrar reparación"
                OnClick="Borrar"
                OnClientClick="return confirm('¿Está seguro de que desea borrar esta reparación?');" />

            <asp:Button ID="btnAsignar" runat="server"
                CssClass="boton boton-agregar"
                Text="Asignar técnico"
                OnClick="Asignar" />

            <asp:Button ID="btnActualizar" runat="server"
                CssClass="boton boton-modificar"
                Text="Actualizar estado"
                OnClick="Actualizar" />

        </div>

        <p>
            <asp:Label ID="mensaje" runat="server"
                EnableViewState="false" />
        </p>

        <p><a href="menu.aspx">Volver al menú</a></p>

    </section>

</div>
</main>

</form>
</body>
</html>