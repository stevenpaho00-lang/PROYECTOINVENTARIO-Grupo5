<%@ Page Language="C#" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.Configuration" %>

<script runat="server">
 string Conexion { get { return ConfigurationManager.ConnectionStrings["conexionGrupo5"].ConnectionString; } }
 protected void Page_Load(object sender, EventArgs e) { if(!IsPostBack) Refrescar(); }
 void Refrescar() { try { using(var c=new SqlConnection(Conexion)) using(var a=new SqlDataAdapter("SELECT * FROM USUARIOS ORDER BY USUARIOID",c)) { var d=new DataTable(); a.Fill(d); GridView1.DataSource=d; GridView1.DataBind(); } } catch(SqlException) { mensaje.Text="No se pudo consultar la base de datos. Revise la conexión."; } }
 protected void btnagregar_Click(object s, EventArgs e) { Guardar(0); }
 protected void btnborrar_Click(object s, EventArgs e) { Guardar(1); }
 protected void btnmodificar_Click(object s, EventArgs e) { Guardar(2); }
 void Guardar(int op) { try {
 using(var c=new SqlConnection(Conexion)) using(var cmd=c.CreateCommand()) {
cmd.CommandText = op==0 ? "INSERT INTO USUARIOS (NOMBRE,CORREOELECTRONICO,TELEFONO) VALUES (@NOMBRE,@CORREOELECTRONICO,@TELEFONO)" : op==1 ? "DELETE FROM USUARIOS WHERE USUARIOID=@id" : "UPDATE USUARIOS SET NOMBRE=@NOMBRE,CORREOELECTRONICO=@CORREOELECTRONICO,TELEFONO=@TELEFONO WHERE USUARIOID=@id";
if(op!=0) { int id; if(!int.TryParse(txtUSUARIOID.Text,out id)||id<=0) throw new ArgumentException("Ingrese un ID válido."); cmd.Parameters.Add("@id",SqlDbType.Int).Value=id; }
if(op!=1) {
if(string.IsNullOrWhiteSpace(txtNOMBRE.Text)||txtNOMBRE.Text.Length>50) throw new ArgumentException("Revise Nombre."); cmd.Parameters.Add("@NOMBRE",SqlDbType.NVarChar,50).Value=txtNOMBRE.Text.Trim();
if(string.IsNullOrWhiteSpace(txtCORREOELECTRONICO.Text)||txtCORREOELECTRONICO.Text.Length>100) throw new ArgumentException("Revise Correo electrónico."); cmd.Parameters.Add("@CORREOELECTRONICO",SqlDbType.NVarChar,100).Value=txtCORREOELECTRONICO.Text.Trim();
if(string.IsNullOrWhiteSpace(txtTELEFONO.Text)||txtTELEFONO.Text.Length>20) throw new ArgumentException("Revise Teléfono."); cmd.Parameters.Add("@TELEFONO",SqlDbType.NVarChar,20).Value=txtTELEFONO.Text.Trim();
} c.Open(); int filas=cmd.ExecuteNonQuery(); mensaje.Text=filas>0 ? "Operación realizada correctamente." : "No se encontró el registro."; } Refrescar(); } catch(ArgumentException ex) { mensaje.Text=Server.HtmlEncode(ex.Message); } catch(SqlException ex) { mensaje.Text=ex.Number==547 ? "No se puede realizar la operación: existen registros relacionados o el equipo no existe." : ex.Number==2627 || ex.Number==2601 ? "El registro ya existe." : "Error de base de datos. Revise la conexión y los datos."; } }
</script>
<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
    <title>Gestión de usuarios</title>
     <link rel="stylesheet" type="text/css" href="css/Estilos.css?v=2" />
</head>
<body>
    <form id="form1" runat="server">
        <main class="pagina">
            <div class="contenedor">
                <header class="encabezado">
                    <h1>Gestión de usuarios</h1>
                    <p>Administra usuarios de forma sencilla.</p>
                </header>
                <section class="tarjeta">
                    <div class="tabla-contenedor">
                        <asp:GridView runat="server" ID="GridView1" CssClass="grid-productos" HeaderStyle-CssClass="grid-encabezado" RowStyle-CssClass="grid-fila"></asp:GridView>
                    </div>
                    <div class="formulario"><div class="campo"><asp:Label runat="server" AssociatedControlID="txtUSUARIOID" Text="ID del usuario"/><asp:TextBox runat="server" ID="txtUSUARIOID" /></div>
<div class="campo"><asp:Label runat="server" AssociatedControlID="txtNOMBRE" Text="Nombre"/><asp:TextBox runat="server" ID="txtNOMBRE" MaxLength="50"/></div>
<div class="campo"><asp:Label runat="server" AssociatedControlID="txtCORREOELECTRONICO" Text="Correo electrónico"/><asp:TextBox runat="server" ID="txtCORREOELECTRONICO" MaxLength="100"/></div>
<div class="campo"><asp:Label runat="server" AssociatedControlID="txtTELEFONO" Text="Teléfono"/><asp:TextBox runat="server" ID="txtTELEFONO" MaxLength="20"/></div>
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
