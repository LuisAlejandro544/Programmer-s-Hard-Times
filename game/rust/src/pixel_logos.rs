//! Generador procedural de logos Pixel Art 24x24 en Rust puro (sin .svg).
//!
//! Propósito de este archivo:
//! - Dibujar en memoria arreglos RGBA8 de 24x24 píxeles para:
//!   1) Empresas competidoras (nombres inventados con emblemas retro).
//!   2) Motores de videojuegos y stacks web populares de cada época.
//!   3) Plataformas de hardware (PCs, consolas y teléfonos).
//!   4) Logos seleccionables para los sitios y servicios web del jugador.

use crate::pixel_art::PixelCanvas;

/// Construye un logo RGBA8 de 24x24 según su identificador.
/// Si el identificador no coincide, dibuja un emblema genérico de circuito ámbar.
pub fn build_logo_rgba(logo_id: &str) -> Vec<u8> {
    let mut c = PixelCanvas::new(24, 24, [0, 0, 0, 0]);
    let bg = [28, 34, 42, 255];
    let border = [74, 85, 104, 255];
    let amber = [255, 176, 0, 255];
    let amber_dark = [180, 83, 9, 255];
    let cream = [243, 239, 230, 255];
    let sage = [82, 168, 138, 255];
    let rust_red = [196, 82, 62, 255];
    let blue = [72, 146, 206, 255];
    let cyan = [110, 214, 224, 255];
    let purple = [148, 108, 204, 255];

    // Marco base sobrio para todos los logos
    c.fill_rect(1, 1, 22, 22, bg);
    c.draw_rect_outline(1, 1, 22, 22, border);

    match logo_id {
        // ============================================================
        // LOGOS DE EMPRESAS COMPETIDORAS (NOMBRES INVENTADOS)
        // ============================================================
        "comp_bitforge" => {
            // Yunque de píxeles + chispa dorada
            c.draw_rect_outline(1, 1, 22, 22, amber_dark);
            c.fill_rect(5, 10, 14, 3, cream);
            c.fill_rect(4, 9, 5, 2, cream);
            c.fill_rect(9, 13, 6, 4, [132, 142, 156, 255]);
            c.fill_rect(6, 17, 12, 2, [104, 114, 128, 255]);
            c.fill_rect(11, 5, 2, 3, amber);
            c.set_px(9, 6, amber);
            c.set_px(14, 6, amber);
        }
        "comp_starline" => {
            // Estrella fugaz azul/dorada
            c.draw_rect_outline(1, 1, 22, 22, blue);
            c.fill_rect(5, 14, 7, 2, blue);
            c.fill_rect(7, 12, 6, 2, cyan);
            c.fill_rect(12, 7, 6, 6, amber);
            c.fill_rect(14, 5, 2, 10, amber);
            c.fill_rect(10, 9, 10, 2, amber);
            c.fill_rect(14, 9, 2, 2, cream);
        }
        "comp_nexored" => {
            // Nodos de red interconectados
            c.draw_rect_outline(1, 1, 22, 22, sage);
            c.fill_rect(7, 7, 10, 1, blue);
            c.fill_rect(7, 16, 10, 1, blue);
            c.fill_rect(7, 7, 1, 10, blue);
            c.fill_rect(16, 7, 1, 10, blue);
            c.fill_rect(8, 11, 8, 2, cyan);
            c.fill_rect(5, 5, 4, 4, amber);
            c.fill_rect(15, 5, 4, 4, sage);
            c.fill_rect(5, 15, 4, 4, sage);
            c.fill_rect(15, 15, 4, 4, amber);
        }
        "comp_vertice" => {
            // Prisma geométrico púrpura
            c.draw_rect_outline(1, 1, 22, 22, purple);
            for row in 0..10 {
                let half = row / 2 + 1;
                let col = if row < 5 { purple } else { cyan };
                c.fill_rect(12 - half, 6 + row, half * 2, 1, col);
            }
            c.fill_rect(11, 16, 2, 2, cream);
        }
        "comp_hiperred" => {
            // Pulso de antena/servidor en rojo y cian
            c.draw_rect_outline(1, 1, 22, 22, cyan);
            c.fill_rect(11, 9, 2, 10, cream);
            c.fill_rect(8, 17, 8, 2, [132, 142, 156, 255]);
            c.draw_rect_outline(8, 5, 8, 6, cyan);
            c.draw_rect_outline(5, 3, 14, 10, blue);
            c.fill_rect(11, 7, 2, 2, amber);
        }
        "comp_solnaciente" => {
            // Sol retro arcade con franjas
            c.draw_rect_outline(1, 1, 22, 22, rust_red);
            c.fill_rect(7, 6, 10, 4, amber);
            c.fill_rect(5, 9, 14, 3, rust_red);
            c.fill_rect(6, 13, 12, 2, amber_dark);
            c.fill_rect(4, 16, 16, 2, cream);
        }
        "comp_buho" => {
            // Búho minimalista de sistemas web
            c.draw_rect_outline(1, 1, 22, 22, sage);
            c.fill_rect(6, 6, 12, 12, sage);
            c.fill_rect(7, 5, 3, 2, sage);
            c.fill_rect(14, 5, 3, 2, sage);
            c.fill_rect(7, 8, 4, 4, cream);
            c.fill_rect(13, 8, 4, 4, cream);
            c.fill_rect(8, 9, 2, 2, bg);
            c.fill_rect(14, 9, 2, 2, bg);
            c.fill_rect(11, 12, 2, 2, amber);
        }

        // ============================================================
        // LOGOS DE MOTORES DE VIDEOJUEGOS Y STACKS WEB
        // ============================================================
        "fw_spritecore" => {
            // Nave/sprite clásico de 8 bits
            c.draw_rect_outline(1, 1, 22, 22, amber);
            c.fill_rect(11, 5, 2, 4, cream);
            c.fill_rect(9, 9, 6, 5, amber);
            c.fill_rect(6, 12, 12, 4, rust_red);
            c.fill_rect(8, 16, 2, 3, cyan);
            c.fill_rect(14, 16, 2, 3, cyan);
        }
        "fw_rasterkit" => {
            // Pincel / rejilla de píxeles multicolor
            c.draw_rect_outline(1, 1, 22, 22, sage);
            c.fill_rect(5, 5, 6, 6, rust_red);
            c.fill_rect(13, 5, 6, 6, amber);
            c.fill_rect(5, 13, 6, 6, blue);
            c.fill_rect(13, 13, 6, 6, sage);
            c.fill_rect(10, 10, 4, 4, cream);
        }
        "fw_cforge" => {
            // Letra "C" de ingeniería sobre engranaje
            c.draw_rect_outline(1, 1, 22, 22, blue);
            c.fill_rect(6, 6, 12, 3, blue);
            c.fill_rect(6, 6, 3, 12, blue);
            c.fill_rect(6, 15, 12, 3, blue);
            c.fill_rect(13, 10, 5, 4, amber);
        }
        "fw_scummscript" => {
            // Pergamino y cursor de aventura gráfica
            c.draw_rect_outline(1, 1, 22, 22, cream);
            c.fill_rect(6, 5, 12, 14, [218, 204, 174, 255]);
            c.fill_rect(8, 8, 8, 2, bg);
            c.fill_rect(8, 12, 6, 2, rust_red);
            c.fill_rect(8, 15, 7, 2, blue);
        }
        "fw_raycore" => {
            // Perspectiva 2.5D / rayo rojo
            c.draw_rect_outline(1, 1, 22, 22, rust_red);
            c.fill_rect(4, 5, 16, 14, [42, 46, 56, 255]);
            c.fill_rect(6, 7, 3, 10, rust_red);
            c.fill_rect(10, 9, 4, 6, amber);
            c.fill_rect(15, 7, 3, 10, rust_red);
        }
        "fw_pixelrpg" => {
            // Espada pixelada dorada
            c.draw_rect_outline(1, 1, 22, 22, amber);
            for i in 0..9 {
                c.fill_rect(15 - i, 5 + i, 3, 3, cream);
            }
            c.fill_rect(6, 13, 6, 2, amber);
            c.fill_rect(5, 16, 3, 3, rust_red);
        }
        "fw_irreal" => {
            // Emblema "U/I" futurista metálico
            c.draw_rect_outline(1, 1, 22, 22, cyan);
            c.fill_rect(6, 5, 3, 11, cream);
            c.fill_rect(15, 5, 3, 11, cream);
            c.fill_rect(8, 15, 8, 3, cyan);
            c.fill_rect(11, 7, 2, 6, amber);
        }
        "fw_spritemaker" => {
            // Martillo + bloque indie verde
            c.draw_rect_outline(1, 1, 22, 22, sage);
            c.fill_rect(6, 6, 12, 5, sage);
            c.fill_rect(10, 11, 4, 8, amber_dark);
            c.fill_rect(7, 7, 3, 3, cream);
        }
        "fw_pocket2d" => {
            // Consola/teléfono portátil
            c.draw_rect_outline(1, 1, 22, 22, cyan);
            c.fill_rect(7, 4, 10, 16, [196, 202, 212, 255]);
            c.fill_rect(9, 6, 6, 6, [34, 88, 76, 255]);
            c.fill_rect(9, 14, 2, 3, bg);
            c.fill_rect(13, 15, 2, 2, rust_red);
        }
        "web_hyperserve" => {
            // Rayo + @ / servidor CGI
            c.draw_rect_outline(1, 1, 22, 22, amber);
            c.fill_rect(12, 4, 4, 5, amber);
            c.fill_rect(8, 9, 8, 4, amber);
            c.fill_rect(8, 13, 4, 6, cyan);
        }
        "web_netpage" => {
            // Ventana de navegador clásica
            c.draw_rect_outline(1, 1, 22, 22, blue);
            c.fill_rect(4, 5, 16, 3, blue);
            c.fill_rect(4, 8, 16, 11, cream);
            c.fill_rect(6, 10, 12, 2, bg);
            c.fill_rect(6, 14, 8, 2, sage);
        }
        "web_hyperphp" => {
            // Óvalo dinámico azul/púrpura
            c.draw_rect_outline(1, 1, 22, 22, purple);
            c.fill_rect(5, 8, 14, 8, purple);
            c.fill_rect(7, 10, 3, 4, cream);
            c.fill_rect(11, 10, 2, 4, amber);
            c.fill_rect(14, 10, 3, 4, cream);
        }
        "web_nodewave" => {
            // Hexágono verde moderno JS
            c.draw_rect_outline(1, 1, 22, 22, sage);
            c.fill_rect(7, 5, 10, 14, sage);
            c.fill_rect(5, 8, 14, 8, sage);
            c.fill_rect(9, 9, 6, 6, bg);
            c.fill_rect(10, 10, 4, 4, amber);
        }

        // ============================================================
        // LOGOS DE PLATAFORMAS / HARDWARE
        // ============================================================
        "plat_commobox64" => {
            // Teclado ancho beige + monitor CRT
            c.draw_rect_outline(1, 1, 22, 22, amber);
            c.fill_rect(6, 5, 12, 8, [216, 208, 188, 255]);
            c.fill_rect(8, 7, 8, 4, [24, 44, 42, 255]);
            c.fill_rect(4, 14, 16, 5, [196, 186, 164, 255]);
            c.fill_rect(6, 15, 12, 2, [64, 58, 52, 255]);
        }
        "plat_pc88" => {
            // Torre/desktop clásica con disquete
            c.draw_rect_outline(1, 1, 22, 22, cream);
            c.fill_rect(5, 5, 14, 9, cream);
            c.fill_rect(7, 7, 10, 5, [28, 52, 34, 255]);
            c.fill_rect(4, 15, 16, 4, [186, 178, 164, 255]);
            c.fill_rect(13, 16, 5, 1, bg);
        }
        "plat_amigo500" => {
            // Caja blanca 16-bit con disquete azul
            c.draw_rect_outline(1, 1, 22, 22, blue);
            c.fill_rect(4, 8, 16, 10, cream);
            c.fill_rect(6, 10, 9, 5, [120, 130, 142, 255]);
            c.fill_rect(16, 11, 2, 4, blue);
            c.fill_rect(16, 5, 4, 2, rust_red);
        }
        "plat_pc486" => {
            // Chip 32-bit con pines dorados
            c.draw_rect_outline(1, 1, 22, 22, amber);
            c.fill_rect(6, 6, 12, 12, [48, 54, 64, 255]);
            c.draw_rect_outline(6, 6, 12, 12, amber);
            for p in (7..17).step_by(3) {
                c.fill_rect(p, 4, 1, 2, amber);
                c.fill_rect(p, 18, 1, 2, amber);
            }
            c.fill_rect(9, 9, 6, 6, cyan);
        }
        "plat_playsphere1" => {
            // Consola gris CD con tapa circular
            c.draw_rect_outline(1, 1, 22, 22, [160, 170, 182, 255]);
            c.fill_rect(4, 7, 16, 10, [168, 174, 182, 255]);
            c.draw_rect_outline(8, 8, 8, 8, [92, 98, 108, 255]);
            c.fill_rect(11, 11, 2, 2, bg);
            c.fill_rect(5, 15, 2, 1, sage);
        }
        "plat_pentium98" => {
            // Torre PC + GPU 3D
            c.draw_rect_outline(1, 1, 22, 22, cyan);
            c.fill_rect(5, 4, 7, 16, cream);
            c.fill_rect(7, 6, 3, 2, blue);
            c.fill_rect(14, 7, 5, 10, sage);
            c.fill_rect(15, 9, 3, 6, amber);
        }
        "plat_pocketphone" => {
            // Smartphone táctil moderno temprano
            c.draw_rect_outline(1, 1, 22, 22, blue);
            c.fill_rect(7, 3, 10, 18, [44, 48, 56, 255]);
            c.draw_rect_outline(7, 3, 10, 18, [180, 188, 198, 255]);
            c.fill_rect(9, 5, 6, 11, blue);
            c.fill_rect(10, 7, 4, 3, amber);
            c.fill_rect(11, 18, 2, 1, cream);
        }

        // ============================================================
        // LOGOS DE WEBS DEL JUGADOR Y COMPETENCIA
        // ============================================================
        "weblogo_globe" => {
            c.draw_rect_outline(1, 1, 22, 22, cyan);
            c.fill_rect(6, 6, 12, 12, blue);
            c.fill_rect(11, 6, 2, 12, cyan);
            c.fill_rect(6, 11, 12, 2, cyan);
            c.draw_rect_outline(8, 6, 8, 12, cream);
        }
        "weblogo_forum" => {
            // Burbuja de diálogo / comunidad
            c.draw_rect_outline(1, 1, 22, 22, amber);
            c.fill_rect(5, 6, 14, 9, amber);
            c.fill_rect(7, 15, 3, 3, amber);
            c.fill_rect(7, 9, 10, 2, bg);
            c.fill_rect(7, 12, 6, 1, bg);
        }
        "weblogo_shop" => {
            // Carrito / bolsa de comercio
            c.draw_rect_outline(1, 1, 22, 22, sage);
            c.draw_rect_outline(9, 5, 6, 4, cream);
            c.fill_rect(6, 8, 12, 11, sage);
            c.fill_rect(10, 11, 4, 5, amber);
        }
        "weblogo_tool" => {
            // Terminal / llave inglesa
            c.draw_rect_outline(1, 1, 22, 22, cream);
            c.fill_rect(5, 6, 14, 12, [22, 30, 36, 255]);
            c.fill_rect(7, 9, 3, 2, amber);
            c.fill_rect(10, 11, 2, 2, amber);
            c.fill_rect(7, 13, 3, 2, amber);
            c.fill_rect(13, 13, 4, 2, sage);
        }
        "weblogo_arcade" => {
            // Control / joystick web
            c.draw_rect_outline(1, 1, 22, 22, rust_red);
            c.fill_rect(5, 9, 14, 8, [64, 74, 88, 255]);
            c.fill_rect(7, 11, 2, 4, cream);
            c.fill_rect(6, 12, 4, 2, cream);
            c.fill_rect(14, 11, 2, 2, rust_red);
            c.fill_rect(16, 13, 2, 2, amber);
        }
        "weblogo_news" => {
            // Periódico / boletín digital
            c.draw_rect_outline(1, 1, 22, 22, cream);
            c.fill_rect(5, 5, 14, 14, cream);
            c.fill_rect(7, 7, 10, 3, rust_red);
            c.fill_rect(7, 12, 4, 4, blue);
            c.fill_rect(12, 12, 5, 2, bg);
            c.fill_rect(12, 15, 5, 2, bg);
        }
        "weblogo_cloud" => {
            // Nube / base de datos
            c.draw_rect_outline(1, 1, 22, 22, blue);
            c.fill_rect(8, 7, 8, 5, cream);
            c.fill_rect(5, 10, 14, 6, cream);
            c.fill_rect(7, 13, 10, 2, blue);
        }
        "weblogo_stream" => {
            // Reproductor multimedia
            c.draw_rect_outline(1, 1, 22, 22, rust_red);
            c.fill_rect(4, 6, 16, 12, rust_red);
            c.fill_rect(10, 9, 2, 6, cream);
            c.fill_rect(12, 10, 2, 4, cream);
            c.fill_rect(14, 11, 2, 2, cream);
        }
        _ => {
            // Emblema genérico de microchip
            c.draw_rect_outline(1, 1, 22, 22, amber);
            c.fill_rect(7, 7, 10, 10, [52, 64, 78, 255]);
            c.draw_rect_outline(7, 7, 10, 10, amber);
            c.fill_rect(10, 10, 4, 4, amber);
        }
    }

    c.data
}
