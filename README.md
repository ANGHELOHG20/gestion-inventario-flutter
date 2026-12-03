# Sistema de Gestión de Inventarios

Aplicación móvil desarrollada en **Flutter** para la gestión integral de inventarios, ventas y control de stock de una tienda.

##  Módulos Implementados
*   **Login Seguro:** Autenticación con bloqueo tras intentos fallidos.
*   **Dashboard:** Estadísticas en tiempo real, gráfico dinámico y alertas de stock.
*   **Inventario:** CRUD completo con SKU, costos, precios y filtros por categoría.
*   **Punto de Venta (Carrito):** Registro de ventas múltiples con cálculo de total a pagar.
*   **Ingresos / Salidas:** Gestión de entradas de mercancía y mermas.
*   **Perfil de Tienda:** Configuración de datos del negocio y moneda (Q, $, €, S/, etc.).
*   **Modo Oscuro:** Tema global adaptativo.

##  Arquitectura de Software
El proyecto implementa una **Arquitectura en Capas (MVC simplificado)**:
*   `lib/models/` — Entidades de datos (Item, Movimiento).
*   `lib/screens/` — Vistas y Controladores (Interfaz de usuario).
*   `lib/services/` — Lógica de negocio y persistencia (DataManager, ThemeManager).
*   `lib/utils/` — Funciones reutilizables (Validaciones).

## Tecnologías
*   Flutter (Dart)
*   SharedPreferences (Almacenamiento local)
*   fl_chart (Gráficos estadísticos)

## Autor
*   **Anghelo Iker HG**
*   Proyecto Final Universitario
