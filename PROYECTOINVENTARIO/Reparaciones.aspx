
<%@ Page Language="C#" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.Configuration" %>
<%@ Import Namespace="System.Globalization" %>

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
            Refrescar();
        }
    }

    void Refrescar()
    {
        try
        {
            using (SqlConnection con = new SqlConnection(Conexion))
            {
                SqlDataAdapter da = new SqlDataAdapter(
                    "SELECT * FROM REPARACIONES ORDER BY REPARACIONID", con);

                DataTable dt = new DataTable();
                da.Fill(dt);

                GridView1.DataSource = dt;
                GridView1.DataBind();
            }
        }
        catch (SqlException)
        {
            mensaje.Text = "No se pudieron cargar las reparaciones.";
        }
    }

    protected void btnagregar_Click(object sender, EventArgs e)
    {
        Guardar(0);
    }

    protected void btnborrar_Click(object sender, EventArgs e)
    {
        Guardar(1);
    }

    protected void btnmodificar_Click(object sender, EventArgs e)
    {
        Guardar(2);
    }

    void Guardar(int operacion)
    {
        try
        {
            using (SqlConnection con = new SqlConnection(Conexion))
            using (SqlCommand cmd = con.CreateCommand())
            {
                if (operacion == 0)
                {
                    cmd.CommandText =
                        "INSERT INTO REPARACIONES " +
                        "(EQUIPOID, FECHASOLICITUD, ESTADO) " +
                        "VALUES (@equipo, @fecha, @estado)";
                }
                else if (operacion == 1)
                {
                    cmd.CommandText =
                        "DELETE FROM REPARACIONES " +
                        "WHERE REPARACIONID = @id";
                }
                else
                {
                    cmd.CommandText =
                        "UPDATE REPARACIONES SET " +
                        "EQUIPOID = @equipo, " +
                        "FECHASOLICITUD = @fecha, " +
                        "ESTADO = @estado " +
                        "WHERE REPARACIONID = @id";
                }

                if (operacion != 0)
                {
                    int id;

                    if (!int.TryParse(txtREPARACIONID.Text, out id) || id <= 0)
                    {
                        mensaje.Text = "Ingrese un ID de reparación válido.";
                        return;
                    }

                    cmd.Parameters.Add("@id", SqlDbType.Int).Value = id;
                }

                if (operacion != 1)
                {
                    int equipo;
                    DateTime fecha;

                    if (!int.TryParse(txtEQUIPOID.Text, out equipo) || equipo <= 0)
                    {
                        mensaje.Text = "Ingrese un ID de equipo válido.";
                        return;
                    }

                    if (!DateTime.TryParseExact(
                        txtFECHASOLICITUD.Text,
                        "yyyy-MM-dd",
                        CultureInfo.InvariantCulture,
                        DateTimeStyles.None,
                        out fecha) || fecha.Year < 1753)
                    {
                        mensaje.Text = "Ingrese una fecha válida.";
                        return;
                    }

                    cmd.Parameters.Add("@equipo", SqlDbType.Int).Value = equipo;
                    cmd.Parameters.Add("@fecha", SqlDbType.DateTime).Value = fecha;
                    cmd.Parameters.Add("@estado", SqlDbType.NVarChar, 20).Value =
                        txtESTADO.SelectedValue;
                }

                con.Open();

                int filas = cmd.ExecuteNonQuery();

                mensaje.Text = filas > 0
                    ? "Operación realizada correctamente."
                    : "No se encontró la reparación.";

                Refrescar();
            }
        }
        catch (SqlException ex)
        {
            if (ex.Number == 547)
            {
                mensaje.Text = "El equipo no existe o la reparación tiene registros asociados.";
            }
            else
            {
                mensaje.Text = "No se pudo realizar la operación.";
            }
        }
    }

</script>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">

<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />

    <title>Gestión de reparaciones</title>

    <link rel="stylesheet" type="text/css" href="css/Estilos.css" />
</head>

<body>

    <form id="form1" runat="server">

        <main class="pagina">

            <div class="contenedor">

                <header class="encabezado">

                    <h1>Gestión de reparaciones</h1>

                    <p>Administra reparaciones de forma sencilla.</p>

                </header>

                <section class="tarjeta">

                    <div class="tabla-contenedor">

                        <asp:GridView
                            ID="GridView1"
                            runat="server"
                            CssClass="grid-productos"
                            HeaderStyle-CssClass="grid-encabezado"
                            RowStyle-CssClass="grid-fila">
                        </asp:GridView>

                    </div>

                    <div class="formulario">

                        <div class="campo">

                            <asp:Label
                                runat="server"
                                Text="ID de reparación"
                                AssociatedControlID="txtREPARACIONID" />

                            <asp:TextBox
                                ID="txtREPARACIONID"
                                runat="server"
                                TextMode="Number" />

                        </div>

                        <div class="campo">

                            <asp:Label
                                runat="server"
                                Text="ID del equipo"
                                AssociatedControlID="txtEQUIPOID" />

                            <asp:TextBox
                                ID="txtEQUIPOID"
                                runat="server"
                                TextMode="Number" />

                        </div>

                        <div class="campo">

                            <asp:Label
                                runat="server"
                                Text="Fecha de solicitud"
                                AssociatedControlID="txtFECHASOLICITUD" />

                            <asp:TextBox
                                ID="txtFECHASOLICITUD"
                                runat="server"
                                TextMode="Date" />

                        </div>

                        <div class="campo">

                            <asp:Label
                                runat="server"
                                Text="Estado"
                                AssociatedControlID="txtESTADO" />

                            <asp:DropDownList
                                ID="txtESTADO"
                                runat="server">

                                <asp:ListItem Value="PENDIENTE">
                                    PENDIENTE
                                </asp:ListItem>

                                <asp:ListItem Value="EN PROCESO">
                                    EN PROCESO
                                </asp:ListItem>

                                <asp:ListItem Value="COMPLETADO">
                                    COMPLETADO
                                </asp:ListItem>

                            </asp:DropDownList>

                        </div>

                    </div>

                    <div class="acciones">

                        <asp:Button
                            ID="btnagregar"
                            runat="server"
                            Text="Agregar"
                            CssClass="boton boton-agregar"
                            OnClick="btnagregar_Click" />

                        <asp:Button
                            ID="btnborrar"
                            runat="server"
                            Text="Borrar"
                            CssClass="boton boton-borrar"
                            OnClick="btnborrar_Click"
                            OnClientClick="return confirm('¿Desea borrar esta reparación?');" />

                        <asp:Button
                            ID="btnmodificar"
                            runat="server"
                            Text="Modificar"
                            CssClass="boton boton-modificar"
                            OnClick="btnmodificar_Click" />

                    </div>

                    <p>
                        <asp:Label ID="mensaje" runat="server" />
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