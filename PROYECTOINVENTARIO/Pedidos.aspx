<%@ Page Language="C#" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.Configuration" %>

<script runat="server">
 string Conexion { get { return ConfigurationManager.ConnectionStrings["conexionGrupo5"].ConnectionString; } }
 protected void Page_Load(object sender, EventArgs e) { if(!IsPostBack) Refrescar(); }
 void Refrescar() { try { using(var c=new SqlConnection(Conexion)) using(var a=new SqlDataAdapter("SELECT * FROM REPARACIONES ORDER BY REPARACIONID",c)) { var d=new DataTable(); a.Fill(d); GridView1.DataSource=d; GridView1.DataBind(); } } catch(SqlException) { mensaje.Text="No se pudo consultar la base de datos. Revise la conexión."; } }
 protected void btnagregar_Click(object s, EventArgs e) { Guardar(0); }
 protected void btnborrar_Click(object s, EventArgs e) { Guardar(1); }
 protected void btnmodificar_Click(object s, EventArgs e) { Guardar(2); }
 void Guardar(int op) { try {
 using(var c=new SqlConnection(Conexion)) using(var cmd=c.CreateCommand()) {
cmd.CommandText = op==0 ? "INSERT INTO REPARACIONES (EQUIPOID,FECHASOLICITUD,ESTADO) VALUES (@EQUIPOID,@FECHASOLICITUD,@ESTADO)" : op==1 ? "DELETE FROM REPARACIONES WHERE REPARACIONID=@id" : "UPDATE REPARACIONES SET EQUIPOID=@EQUIPOID,FECHASOLICITUD=@FECHASOLICITUD,ESTADO=@ESTADO WHERE REPARACIONID=@id";
if(op!=0) { int id; if(!int.TryParse(txtREPARACIONID.Text,out id)||id<=0) throw new ArgumentException("Ingrese un ID válido."); cmd.Parameters.Add("@id",SqlDbType.Int).Value=id; }
if(op!=1) {
int n; if(!int.TryParse(txtEQUIPOID.Text,out n)||n<=0) throw new ArgumentException("Ingrese un equipo válido."); cmd.Parameters.Add("@EQUIPOID",SqlDbType.Int).Value=n;
DateTime fecha; if(!DateTime.TryParseExact(txtFECHASOLICITUD.Text,"yyyy-MM-dd",System.Globalization.CultureInfo.InvariantCulture,System.Globalization.DateTimeStyles.None,out fecha) || fecha < new DateTime(1753, 1, 1)) throw new ArgumentException("Ingrese una fecha válida."); cmd.Parameters.Add("@FECHASOLICITUD",SqlDbType.DateTime).Value=fecha;
if(string.IsNullOrWhiteSpace(txtESTADO.Text)||txtESTADO.Text.Length>20) throw new ArgumentException("Revise Estado."); cmd.Parameters.Add("@ESTADO",SqlDbType.NVarChar,20).Value=txtESTADO.Text.Trim();
} c.Open(); int filas=cmd.ExecuteNonQuery(); mensaje.Text=filas>0 ? "Operación realizada correctamente." : "No se encontró el registro."; } Refrescar(); } catch(ArgumentException ex) { mensaje.Text=Server.HtmlEncode(ex.Message); } catch(SqlException ex) { mensaje.Text=ex.Number==547 ? "No se puede realizar la operación: existen registros relacionados o el equipo no existe." : ex.Number==2627 || ex.Number==2601 ? "El registro ya existe." : "Error de base de datos. Revise la conexión y los datos."; } }
</script>
<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
    <title>Gestión de pedidos</title>
     <link rel="stylesheet" type="text/css" href="css/Estilos.css" />
</head>
<body>
    <form id="form1" runat="server">
        <main class="pagina">
            <div class="contenedor">
                <header class="encabezado">
                    <h1>Gestión de pedidos</h1>
                    <p>Administra pedidos de forma sencilla.</p>
                </header>
                <section class="tarjeta">
                    <div class="tabla-contenedor">
                        <asp:GridView runat="server" ID="GridView1" CssClass="grid-productos" HeaderStyle-CssClass="grid-encabezado" RowStyle-CssClass="grid-fila"></asp:GridView>
                    </div>
                    <div class="formulario"><div class="campo"><asp:Label runat="server" AssociatedControlID="txtREPARACIONID" Text="ID del pedido"/><asp:TextBox runat="server" ID="txtREPARACIONID" /></div>
<div class="campo"><asp:Label runat="server" AssociatedControlID="txtEQUIPOID" Text="ID del equipo"/><asp:TextBox runat="server" ID="txtEQUIPOID" /></div>
<div class="campo"><asp:Label runat="server" AssociatedControlID="txtFECHASOLICITUD" Text="Fecha de solicitud"/><asp:TextBox runat="server" ID="txtFECHASOLICITUD" TextMode="Date"/></div>
<div class="campo"><asp:Label runat="server" AssociatedControlID="txtESTADO" Text="Estado"/><asp:TextBox runat="server" ID="txtESTADO" MaxLength="20"/></div>
</div><div class="acciones">
                        <asp:Button ID="btnagregar" CssClass="boton boton-agregar" Text="Agregar" runat="server" OnClick="btnagregar_Click" />
                        <asp:Button ID="btnborrar" CssClass="boton boton-borrar" Text="Borrar" runat="server" OnClick="btnborrar_Click" OnClientClick="return confirm('¿Borrar este registro?');" />
                        <asp:Button ID="btnmodificar" CssClass="boton boton-modificar" Text="Modificar" runat="server" OnClick="btnmodificar_Click" />
                    </div>
                <asp:Label ID="mensaje" runat="server" EnableViewState="false"/><p><a href="menu.aspx">Volver al menú</a></p></section>
            </div>
        </main>
    </form>
</body>
</html>
