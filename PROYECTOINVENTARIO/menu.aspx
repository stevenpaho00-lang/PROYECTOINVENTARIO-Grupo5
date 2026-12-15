<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="menu.aspx.cs" Inherits="PROYECTOINVENTARIO.menu" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
    <title>Menú principal</title>
    <style>
        :root { --azul-profundo: #123b52; --azul: #176b87; --turquesa: #2aa889; --crema: #f7f4ed; }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            min-height: 100vh;
            background: linear-gradient(135deg, #eaf5f2, var(--crema));
            color: #243746;
            font-family: "Segoe UI", Arial, sans-serif;
        }
        .barra {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 0 7%;
            background: var(--azul-profundo);
            box-shadow: 0 4px 14px rgba(18, 59, 82, .22);
        }
        .marca {
            color: #fff;
            font-size: 1.15rem;
            font-weight: 700;
            letter-spacing: .4px;
            white-space: nowrap;
        }
        .navegacion {
            display: flex;
            flex-wrap: wrap;
            justify-content: flex-end;
            list-style: none;
            margin: 0;
            padding: 0;
        }
        .navegacion a {
            display: block;
            padding: 20px 16px;
            border-bottom: 4px solid transparent;
            color: #f2fbf9;
            text-decoration: none;
            font-weight: 600;
            transition: background .2s, color .2s, border-color .2s;
        }
        .navegacion a:hover,
        .navegacion a:focus {
            background: rgba(42, 168, 137, .2);
            border-bottom-color: var(--turquesa);
            color: #fff;
            outline: none;
        }
        .navegacion a.activo {
            background: var(--turquesa);
            border-bottom-color: #b6e9d8;
            color: #fff;
        }
        .bienvenida {
            max-width: 900px;
            margin: 80px auto;
            padding: 42px 30px;
            text-align: center;
        }
        .bienvenida h1 { margin: 0 0 12px; color: var(--azul-profundo); font-size: 2.4rem; }
        .bienvenida p { margin: 0; color: #5c737d; font-size: 1.1rem; }
        @media (max-width: 700px) {
            .barra { flex-direction: column; align-items: stretch; gap: 0; padding: 16px 5% 0; }
            .marca { padding-bottom: 14px; text-align: center; }
            .navegacion { justify-content: center; }
            .navegacion a { padding: 13px 10px; font-size: .9rem; }
            .bienvenida { margin: 45px 18px; padding: 25px 10px; }
            .bienvenida h1 { font-size: 1.9rem; }
        }
</style>
</head>
<body>
    <form id="form1" runat="server">
        <nav class="barra" aria-label="Navegación principal">
            <div class="marca">Inventario</div>
            <ul class="navegacion">
                <li><a class="activo" href="menu.aspx">Inicio</a></li>
                <li><a href="Productos.aspx">Productos</a></li>
                <li><a href="tecnicos.aspx">Técnicos</a></li>
                <li><a href="Usuarios.aspx">Usuarios</a></li>
                    <li><a href="Equipos.aspx">Equipos</a></li>
                <li><a href="Pedidos.aspx">Pedidos</a></li>
                <li><a href="Reparaciones.aspx">Reparaciones</a></li>
                <li><a href="#contacto">Contacto</a></li>
                <li><a href="#acerca">Acerca de</a></li>
                <li><a href="https://www.amazon.com" target="_blank" rel="noopener noreferrer">Amazon</a></li>
            </ul>
        </nav>
        <main class="bienvenida">
            <h1>Gestión de inventario</h1>
            <p>Organiza tus productos con una experiencia clara, moderna y sencilla.</p>
        </main>
    </form>
</body>
</html>
