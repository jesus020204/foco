# foco

Aplicación móvil de exploración cinematográfica desarrollada en **Flutter** como proyecto final de **Programación 3**. Construida bajo una identidad visual **Bento-grid en tema claro**, conectada en tiempo real a la API de **The Movie Database (TMDB)**.

## Descarga del APK

* **Instalador Android (v1.0.0):** [Descargar foco.apk desde Google Drive](https://drive.google.com/file/d/1KBjeJz7zFlfBiPEJhzg54YvywqhSAA34/view?usp=drive_link)

> **Nota de instalación:** Al instalar el archivo `foco.apk` en un dispositivo Android, es necesario habilitar la opción de *"Instalar aplicaciones de orígenes desconocidos"* si el sistema lo solicita.

---

## ¿Qué hace la aplicación?

**foco** permite descubrir películas en cartelera, populares y mejor valoradas en tiempo real, consultar sus fichas completas con reparto y calificación oficial de TMDB, buscar cualquier título al instante, ver tráilers oficiales sin salir de la app y guardar películas pendientes en una lista personal persistente.

## Guía rápida de uso

1. **Explorar el catálogo (`HomeScreen`):**
   * Desliza las tarjetas apiladas en la sección **En cartelera** para recorrer los estrenos actuales.
   * Desplázate horizontalmente en **Populares** y **Mejor valoradas**; la lista carga nuevas páginas automáticamente al llegar al final.
2. **Buscar películas (`FocoSearchDelegate`):**
   * Toca el ícono de búsqueda en la barra superior y escribe el título que deseas encontrar.
   * Verás sugerencias instantáneas mientras escribes y el listado completo de resultados al confirmar la búsqueda.
3. **Ver ficha completa y tráiler (`DetailsScreen` y `TrailerScreen`):**
   * Toca cualquier póster o resultado para abrir su sinopsis, calificación de TMDB y reparto principal.
   * Presiona el botón de **Ver tráiler** para reproducir el adelanto oficial de YouTube directamente dentro de la app.
   * Toca el botón de guardado para añadir o quitar la película de tu Watchlist.
4. **Gestionar tu lista (`WatchlistScreen`):**
   * Accede a tus películas guardadas desde la navegación principal; la lista se conserva en el dispositivo incluso al cerrar la aplicación.
   * Puedes eliminar películas individualmente o vaciar toda la lista con confirmación previa.
5. **Conocer al equipo (`AboutScreen`):**
   * Consulta la ficha de los desarrolladores, la información de la materia y envía sugerencias mediante el formulario integrado.

---

## Identidad visual y tecnología

* **Estética:** Bento-grid en tema claro.
* **Paleta de colores:** Fondo `#F4F5F8` | Primario `#3B38F2` | Acento `#CEF47A` | Contraste `#141416`.
* **Tipografía:** DM Sans (fuente local).
* **Gestión de estado y persistencia:** `Provider` (`MultiProvider` + `ChangeNotifier`) y `SharedPreferences`.
* **Consumo de API y multimedia:** `http` (TMDB API), `card_swiper` y `youtube_player_flutter`.

## Estructura del proyecto

## Estructura del proyecto

```text
lib/
├── main.dart
├── models/       # Modelos de datos y respuestas de TMDB (Movie, Cast, Video)
├── providers/    # Estado global, consumo de API, caché y Watchlist
├── routes/       # Rutas centralizadas (AppRoutes)
├── screens/      # Vistas principales (Home, Details, Trailer, Watchlist, About)
├── search/       # Delegado de búsqueda en tiempo real
├── themes/       # Configuración de tema y paleta (AppTheme)
└── widgets/      # Componentes reutilizables (BentoContainer, CardSwiper, MovieSlider, RatingBadge)
```

## Autores

* **Jesús Ernández**
* **Abdul Aboujokh**