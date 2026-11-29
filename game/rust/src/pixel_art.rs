//! Generador procedural de gráficos Pixel Art 2D / 2.5D en Rust puro (sin .svg).
//!
//! Propósito de este archivo:
//! - Construir en memoria arreglos de píxeles RGBA8 (para crear `Image` e `ImageTexture` en Godot).
//! - Generar el escenario del garaje de los años 80 con vista cenital inclinada (2.5D),
//!   la computadora retro CommoBox 64 con pantalla CRT animada, cajas, estantería y rack de servidor.
//! - Generar al personaje personalizable (tono de piel, estilo y color de pelo, camisa,
//!   accesorios como gafas/gorra/audífonos) con animación de tecleo cuadro por cuadro.

use godot::prelude::*;

/// Helper interno para dibujar sobre un lienzo RGBA8 en memoria.
pub struct PixelCanvas {
    pub width: usize,
    pub height: usize,
    pub data: Vec<u8>,
}

impl PixelCanvas {
    pub fn new(width: usize, height: usize, clear: [u8; 4]) -> Self {
        let mut data = Vec::with_capacity(width * height * 4);
        for _ in 0..(width * height) {
            data.extend_from_slice(&clear);
        }
        Self {
            width,
            height,
            data,
        }
    }

    #[inline]
    pub fn set_px(&mut self, x: i32, y: i32, color: [u8; 4]) {
        if x < 0 || y < 0 || x >= self.width as i32 || y >= self.height as i32 {
            return;
        }
        if color[3] == 0 {
            return;
        }
        let idx = ((y as usize) * self.width + (x as usize)) * 4;
        if color[3] == 255 {
            self.data[idx..idx + 4].copy_from_slice(&color);
        } else {
            let a = color[3] as f32 / 255.0;
            let inv = 1.0 - a;
            self.data[idx] = (color[0] as f32 * a + self.data[idx] as f32 * inv) as u8;
            self.data[idx + 1] = (color[1] as f32 * a + self.data[idx + 1] as f32 * inv) as u8;
            self.data[idx + 2] = (color[2] as f32 * a + self.data[idx + 2] as f32 * inv) as u8;
            self.data[idx + 3] = 255;
        }
    }

    pub fn fill_rect(&mut self, x: i32, y: i32, w: i32, h: i32, color: [u8; 4]) {
        for py in y..(y + h) {
            for px in x..(x + w) {
                self.set_px(px, py, color);
            }
        }
    }

    pub fn draw_rect_outline(&mut self, x: i32, y: i32, w: i32, h: i32, color: [u8; 4]) {
        for px in x..(x + w) {
            self.set_px(px, y, color);
            self.set_px(px, y + h - 1, color);
        }
        for py in y..(y + h) {
            self.set_px(x, py, color);
            self.set_px(x + w - 1, py, color);
        }
    }
}

const SKIN_TONES: [[u8; 4]; 4] = [
    [244, 206, 174, 255], // Claro cálido
    [224, 172, 130, 255], // Trigueño
    [176, 120, 82, 255],  // Moreno
    [118, 76, 52, 255],   // Oscuro
];

const HAIR_COLORS: [[u8; 4]; 5] = [
    [34, 30, 36, 255],   // Negro carbón
    [104, 62, 36, 255],  // Castaño
    [206, 162, 74, 255], // Rubio retro
    [164, 58, 44, 255],  // Cobrizo
    [182, 190, 200, 255],// Gris plata
];

const SHIRT_COLORS: [[u8; 4]; 5] = [
    [58, 118, 146, 255], // Azul pizarra
    [172, 82, 58, 255],  // Terracota
    [82, 121, 111, 255], // Verde salvia
    [214, 152, 42, 255], // Ámbar mostaza
    [108, 92, 138, 255], // Violeta sobrio
];

/// Genera un sprite 32x32 del personaje programador según sus rasgos elegidos.
/// `frame`: 0 = reposo, 1 = tecleando mano izq, 2 = tecleando mano der.
pub fn build_character_rgba(
    skin_idx: usize,
    hair_style: usize,
    hair_idx: usize,
    shirt_idx: usize,
    accessory_idx: usize,
    frame: usize,
) -> Vec<u8> {
    let mut c = PixelCanvas::new(32, 32, [0, 0, 0, 0]);
    let skin = SKIN_TONES[skin_idx % SKIN_TONES.len()];
    let skin_shadow = [
        skin[0].saturating_sub(28),
        skin[1].saturating_sub(28),
        skin[2].saturating_sub(28),
        255,
    ];
    let hair = HAIR_COLORS[hair_idx % HAIR_COLORS.len()];
    let shirt = SHIRT_COLORS[shirt_idx % SHIRT_COLORS.len()];
    let shirt_dark = [
        shirt[0].saturating_sub(28),
        shirt[1].saturating_sub(28),
        shirt[2].saturating_sub(28),
        255,
    ];
    let outline = [24, 26, 32, 255];
    let pants = [44, 52, 66, 255];
    let shoe = [30, 32, 36, 255];

    // Sombra suave en el suelo (vista cenital inclinada)
    c.fill_rect(9, 28, 14, 3, [14, 16, 22, 140]);

    // Piernas y zapatos
    c.fill_rect(11, 23, 4, 5, pants);
    c.fill_rect(17, 23, 4, 5, pants);
    c.fill_rect(10, 27, 5, 2, shoe);
    c.fill_rect(17, 27, 5, 2, shoe);

    // Torso (camisa) con contorno
    c.fill_rect(9, 14, 14, 10, outline);
    c.fill_rect(10, 15, 12, 8, shirt);
    c.fill_rect(10, 20, 12, 3, shirt_dark);

    // Brazos animados para simular escritura en teclado
    let left_y = if frame == 1 { 15 } else { 17 };
    let right_y = if frame == 2 { 15 } else { 17 };
    c.fill_rect(7, left_y, 3, 5, shirt_dark);
    c.fill_rect(7, left_y + 4, 3, 2, skin);
    c.fill_rect(22, right_y, 3, 5, shirt_dark);
    c.fill_rect(22, right_y + 4, 3, 2, skin);

    // Cabeza con perspectiva ligeramente cenital
    c.fill_rect(9, 4, 14, 11, outline);
    c.fill_rect(10, 5, 12, 9, skin);
    c.fill_rect(10, 12, 12, 2, skin_shadow);

    // Ojos expresivos
    c.fill_rect(12, 9, 2, 2, [28, 32, 40, 255]);
    c.fill_rect(18, 9, 2, 2, [28, 32, 40, 255]);

    // Estilo de cabello (0: corto clásico, 1: despeinado, 2: largo, 3: rapado/bajo)
    match hair_style % 4 {
        0 => {
            c.fill_rect(10, 4, 12, 3, hair);
            c.fill_rect(10, 6, 2, 3, hair);
            c.fill_rect(20, 6, 2, 3, hair);
        }
        1 => {
            c.fill_rect(9, 3, 14, 4, hair);
            c.fill_rect(11, 2, 3, 2, hair);
            c.fill_rect(17, 2, 4, 2, hair);
            c.fill_rect(10, 6, 2, 2, hair);
            c.fill_rect(20, 6, 2, 2, hair);
        }
        2 => {
            c.fill_rect(9, 4, 14, 3, hair);
            c.fill_rect(9, 6, 2, 8, hair);
            c.fill_rect(21, 6, 2, 8, hair);
        }
        _ => {
            c.fill_rect(11, 4, 10, 2, hair);
        }
    }

    // Accesorios: 0 = Ninguno, 1 = Gafas, 2 = Gorra retro, 3 = Audífonos
    match accessory_idx % 4 {
        1 => {
            // Gafas con reflejo suave
            c.draw_rect_outline(11, 8, 4, 4, [42, 48, 58, 255]);
            c.draw_rect_outline(17, 8, 4, 4, [42, 48, 58, 255]);
            c.fill_rect(15, 9, 2, 1, [42, 48, 58, 255]);
            c.set_px(12, 9, [190, 232, 244, 255]);
            c.set_px(18, 9, [190, 232, 244, 255]);
        }
        2 => {
            // Gorra retro ámbar/pizarra
            c.fill_rect(9, 3, 14, 3, [180, 83, 9, 255]);
            c.fill_rect(10, 5, 14, 2, [255, 176, 0, 255]);
        }
        3 => {
            // Audífonos de estudio
            c.fill_rect(8, 3, 16, 2, [74, 85, 104, 255]);
            c.fill_rect(7, 7, 3, 5, [255, 176, 0, 255]);
            c.fill_rect(22, 7, 3, 5, [255, 176, 0, 255]);
        }
        _ => {}
    }

    c.data
}

/// Genera el escenario completo 320x180 del garaje en vista cenital inclinada (2.5D).
pub fn build_garage_rgba(has_server_rack: bool, anim_tick: usize) -> Vec<u8> {
    let mut c = PixelCanvas::new(320, 180, [30, 36, 43, 255]);

    // Pared trasera (vista 2.5D con profundidad)
    c.fill_rect(0, 0, 320, 56, [45, 55, 65, 255]);
    c.fill_rect(0, 54, 320, 4, [28, 34, 42, 255]);

    // Patrón sutil de ladrillo en pared lateral izquierda y derecha
    for row in 0..5 {
        let y = 8 + row * 9;
        let offset = if row % 2 == 0 { 0 } else { 8 };
        for col in 0..5 {
            let x = 6 + col * 16 + offset;
            c.fill_rect(x, y, 13, 6, [54, 66, 78, 255]);
        }
        for col in 0..5 {
            let x = 228 + col * 16 + offset;
            c.fill_rect(x, y, 13, 6, [54, 66, 78, 255]);
        }
    }

    // Puerta metálica enrollable del garaje al centro-fondo
    c.fill_rect(96, 6, 128, 48, [64, 74, 88, 255]);
    c.draw_rect_outline(96, 6, 128, 48, [34, 40, 48, 255]);
    for slat in (10..52).step_by(6) {
        c.fill_rect(98, slat, 124, 2, [48, 56, 68, 255]);
        c.fill_rect(98, slat + 2, 124, 1, [82, 94, 110, 255]);
    }

    // Piso de concreto del garaje (baldosas grandes con juntas sutiles y manchas de uso)
    c.fill_rect(0, 58, 320, 122, [58, 64, 72, 255]);
    for gx in (0..320).step_by(32) {
        c.fill_rect(gx, 58, 1, 122, [48, 54, 62, 255]);
    }
    for gy in (58..180).step_by(24) {
        c.fill_rect(0, gy, 320, 1, [48, 54, 62, 255]);
    }
    // Alfombra retro bajo el escritorio
    c.fill_rect(108, 86, 104, 64, [74, 86, 98, 255]);
    c.draw_rect_outline(110, 88, 100, 60, [142, 104, 54, 255]);

    // Cajas de mudanza en la esquina izquierda (ambiente "empezando en el garaje")
    c.fill_rect(22, 68, 30, 24, [154, 116, 74, 255]);
    c.draw_rect_outline(22, 68, 30, 24, [96, 68, 42, 255]);
    c.fill_rect(22, 68, 30, 6, [176, 134, 88, 255]);
    c.fill_rect(35, 68, 4, 24, [186, 164, 116, 255]); // Cinta adhesiva

    c.fill_rect(46, 82, 24, 20, [142, 104, 66, 255]);
    c.draw_rect_outline(46, 82, 24, 20, [92, 64, 38, 255]);
    c.fill_rect(46, 82, 24, 5, [166, 124, 80, 255]);

    // Estantería metálica derecha con manuales y disquetes/casetes
    c.fill_rect(246, 42, 54, 48, [44, 52, 62, 255]);
    c.draw_rect_outline(246, 42, 54, 48, [26, 30, 38, 255]);
    for shelf_y in [54, 68, 82] {
        c.fill_rect(248, shelf_y, 50, 3, [76, 88, 104, 255]);
    }
    // Libros técnicos y cajas de software
    c.fill_rect(252, 46, 6, 8, [180, 83, 9, 255]);
    c.fill_rect(259, 47, 5, 7, [82, 121, 111, 255]);
    c.fill_rect(266, 45, 7, 9, [214, 152, 42, 255]);
    c.fill_rect(276, 60, 14, 8, [158, 71, 51, 255]);

    // Rack de servidor opcional si el jugador alquiló servidor dedicado
    if has_server_rack {
        c.fill_rect(210, 44, 28, 46, [30, 36, 44, 255]);
        c.draw_rect_outline(210, 44, 28, 46, [18, 22, 28, 255]);
        for u in 0..4 {
            let uy = 49 + u * 9;
            c.fill_rect(213, uy, 22, 6, [52, 62, 74, 255]);
            let led_on = ((anim_tick + u as usize) % 2) == 0;
            c.fill_rect(
                215,
                uy + 2,
                2,
                2,
                if led_on { [82, 214, 140, 255] } else { [40, 86, 62, 255] },
            );
            c.fill_rect(219, uy + 2, 2, 2, [255, 176, 0, 255]);
        }
    }

    // Escritorio principal de madera (vista 2.5D con pata y sombra)
    c.fill_rect(116, 104, 88, 6, [24, 28, 34, 150]); // Sombra en el piso
    c.fill_rect(120, 96, 6, 14, [84, 54, 34, 255]);
    c.fill_rect(194, 96, 6, 14, [84, 54, 34, 255]);
    c.fill_rect(116, 74, 88, 24, [136, 92, 58, 255]); // Superficie superior
    c.fill_rect(116, 96, 88, 5, [104, 68, 40, 255]);  // Borde frontal
    c.draw_rect_outline(116, 74, 88, 27, [72, 46, 26, 255]);

    // Computadora retro "CommoBox 64" + Monitor CRT
    // Carcasa del monitor CRT
    c.fill_rect(144, 58, 32, 24, [216, 208, 188, 255]);
    c.draw_rect_outline(144, 58, 32, 24, [114, 108, 96, 255]);
    // Pantalla CRT oscura con líneas de código animadas
    c.fill_rect(148, 62, 24, 15, [22, 34, 38, 255]);
    let line_len = 8 + ((anim_tick * 5) % 12) as i32;
    c.fill_rect(150, 64, 14, 2, [255, 176, 0, 255]);
    c.fill_rect(150, 68, line_len, 2, [132, 212, 168, 255]);
    c.fill_rect(150, 72, 10, 2, [243, 239, 230, 255]);
    if anim_tick % 2 == 0 {
        c.fill_rect(162, 72, 2, 3, [255, 176, 0, 255]); // Cursor parpadeante
    }

    // Teclado grueso tipo CommoBox 64 frente al monitor
    c.fill_rect(142, 84, 36, 9, [196, 186, 164, 255]);
    c.draw_rect_outline(142, 84, 36, 9, [108, 100, 86, 255]);
    c.fill_rect(145, 86, 30, 4, [72, 66, 58, 255]); // Teclas

    // Unidad de casete / disquete al lado
    c.fill_rect(182, 80, 16, 10, [182, 174, 158, 255]);
    c.draw_rect_outline(182, 80, 16, 10, [98, 92, 82, 255]);
    c.fill_rect(185, 83, 10, 3, [44, 48, 54, 255]);

    // Lámpara de escritorio cálida con halo sutil
    c.fill_rect(122, 76, 8, 5, [62, 72, 86, 255]);
    c.fill_rect(125, 66, 2, 10, [92, 104, 120, 255]);
    c.fill_rect(121, 62, 10, 6, [255, 176, 0, 255]);
    c.fill_rect(118, 68, 22, 18, [255, 196, 80, 32]); // Luz suave sobre escritorio

    // Taza de café en el escritorio
    c.fill_rect(133, 84, 5, 5, [243, 239, 230, 255]);
    c.fill_rect(134, 85, 3, 2, [110, 68, 42, 255]);

    c.data
}

/// Genera un emblema 48x48 de computadora retro de los 80 para el menú principal.
pub fn build_emblem_rgba() -> Vec<u8> {
    let mut c = PixelCanvas::new(48, 48, [0, 0, 0, 0]);
    // Fondo circular/escudo octogonal
    c.fill_rect(6, 4, 36, 40, [45, 55, 65, 255]);
    c.draw_rect_outline(6, 4, 36, 40, [255, 176, 0, 255]);

    // Monitor retro
    c.fill_rect(12, 10, 24, 18, [216, 208, 188, 255]);
    c.draw_rect_outline(12, 10, 24, 18, [74, 85, 104, 255]);
    c.fill_rect(15, 13, 18, 12, [24, 34, 38, 255]);
    c.fill_rect(17, 15, 10, 2, [255, 176, 0, 255]);
    c.fill_rect(17, 19, 13, 2, [132, 212, 168, 255]);

    // Teclado CommoBox
    c.fill_rect(10, 30, 28, 8, [196, 186, 164, 255]);
    c.draw_rect_outline(10, 30, 28, 8, [74, 85, 104, 255]);
    c.fill_rect(13, 32, 22, 4, [62, 58, 52, 255]);

    c.data
}

/// Genera un sprite 16x16 de un bug para el minijuego/panel de depuración.
pub fn build_bug_rgba(frame: usize) -> Vec<u8> {
    let mut c = PixelCanvas::new(16, 16, [0, 0, 0, 0]);
    let body = [180, 68, 52, 255];
    let dark = [40, 24, 28, 255];
    let eye = [255, 200, 70, 255];
    let leg_shift = if frame % 2 == 0 { 0 } else { 1 };

    c.fill_rect(5, 4, 6, 8, dark);
    c.fill_rect(6, 5, 4, 6, body);
    c.set_px(6, 5, eye);
    c.set_px(9, 5, eye);

    // Patitas animadas
    c.fill_rect(3, 5 + leg_shift, 2, 1, dark);
    c.fill_rect(11, 6 - leg_shift, 2, 1, dark);
    c.fill_rect(3, 8 - leg_shift, 2, 1, dark);
    c.fill_rect(11, 8 + leg_shift, 2, 1, dark);
    c.fill_rect(3, 10 + leg_shift, 2, 1, dark);
    c.fill_rect(11, 10 - leg_shift, 2, 1, dark);

    c.data
}

/// Clase expuesta a Godot para generar texturas Pixel Art desde GDScript sin usar .svg.
#[derive(GodotClass)]
#[class(base=RefCounted)]
pub struct PixelSpriteFactory {
    base: Base<RefCounted>,
}

#[godot_api]
impl IRefCounted for PixelSpriteFactory {
    fn init(base: Base<RefCounted>) -> Self {
        Self { base }
    }
}

#[godot_api]
impl PixelSpriteFactory {
    #[func]
    pub fn generate_character_bytes(
        &self,
        skin_idx: i32,
        hair_style: i32,
        hair_idx: i32,
        shirt_idx: i32,
        accessory_idx: i32,
        frame: i32,
    ) -> PackedByteArray {
        let bytes = build_character_rgba(
            skin_idx.max(0) as usize,
            hair_style.max(0) as usize,
            hair_idx.max(0) as usize,
            shirt_idx.max(0) as usize,
            accessory_idx.max(0) as usize,
            frame.max(0) as usize,
        );
        PackedByteArray::from(bytes.as_slice())
    }

    #[func]
    pub fn generate_garage_bytes(&self, has_server_rack: bool, anim_tick: i32) -> PackedByteArray {
        let bytes = build_garage_rgba(has_server_rack, anim_tick.max(0) as usize);
        PackedByteArray::from(bytes.as_slice())
    }

    #[func]
    pub fn generate_emblem_bytes(&self) -> PackedByteArray {
        let bytes = build_emblem_rgba();
        PackedByteArray::from(bytes.as_slice())
    }

    #[func]
    pub fn generate_bug_bytes(&self, frame: i32) -> PackedByteArray {
        let bytes = build_bug_rgba(frame.max(0) as usize);
        PackedByteArray::from(bytes.as_slice())
    }

    /// Genera un logo Pixel Art 24x24 (RGBA8) para empresas, motores, plataformas o sitios web.
    #[func]
    pub fn generate_logo_bytes(&self, logo_id: GString) -> PackedByteArray {
        let bytes = crate::pixel_logos::build_logo_rgba(&logo_id.to_string());
        PackedByteArray::from(bytes.as_slice())
    }
}
