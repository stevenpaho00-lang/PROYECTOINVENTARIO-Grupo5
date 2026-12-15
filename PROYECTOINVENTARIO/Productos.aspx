<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Productos.aspx.cs" Inherits="PROYECTOINVENTARIO.Productos" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
    <title>Catálogo de productos</title>
     <link rel="stylesheet" type="text/css" href="/css/Estilos.css?v=2" />
</head>
<body>
    <form id="form1" runat="server">
        <main class="pagina">
            <div class="contenedor">
                <header class="encabezado">
                    <h1>Catálogo de productos</h1>
                    <p>Administra los productos de tu inventario de forma sencilla.</p>
                </header>

                <section class="tarjeta">
                    <div class="tabla-contenedor">
                        <asp:GridView runat="server" ID="GridView1" CssClass="grid-productos" HeaderStyle-CssClass="grid-encabezado" RowStyle-CssClass="grid-fila"></asp:GridView>
                    </div>
                    <div class="formulario">
                        <div class="campo">
                            <asp:Label ID="lblid" Text="ID del producto" AssociatedControlID="txtid" runat="server"></asp:Label>
                            <asp:TextBox ID="txtid" runat="server"></asp:TextBox>
                        </div>
                        <div class="campo">
                            <asp:Label ID="lblnombre" Text="Nombre" AssociatedControlID="txtnombre" runat="server"></asp:Label>
                            <asp:TextBox ID="txtnombre" runat="server"></asp:TextBox>
                        </div>
                        <div class="campo">
                            <asp:Label ID="lbltipo" Text="Tipo" AssociatedControlID="txttipo" runat="server"></asp:Label>
                            <asp:TextBox ID="txttipo" runat="server"></asp:TextBox>
                        </div>
                    </div>
                    <div class="acciones">
                        <asp:Button ID="btnagregar" CssClass="boton boton-agregar" Text="Agregar" runat="server" OnClick="btnagregar_Click" />
                        <asp:Button ID="btnborrar" CssClass="boton boton-borrar" Text="Borrar" runat="server" OnClick="btnborrar_Click" />
                        <asp:Button ID="btnmodificar" CssClass="boton boton-modificar" Text="Modificar" runat="server" OnClick="btnmodificar_Click" />
                    </div>
                    <p><a href="menu.aspx">Volver al menú</a></p>
                </section>

            </div>
        </main>
    </form>
</body>
</html>
