//! Punto de entrada de la librería nativa GDExtension para "Programmer's Hard Times".
//!
//! Propósito de este archivo:
//! - Declarar los submódulos modulares (`pixel_art`, `lua_bridge`, `simulation`).
//! - Registrar el punto de entrada `gdext_rust_init` que Godot 4.7.2 utiliza para
//!   instanciar `SimulationCore` y `PixelSpriteFactory` tanto en móvil (32/64 bits) como en Linux.

use godot::prelude::*;

pub mod lua_bridge;
pub mod pixel_art;
pub mod pixel_logos;
pub mod simulation;

struct ProgrammersHardTimesExtension;

#[gdextension]
unsafe impl ExtensionLibrary for ProgrammersHardTimesExtension {}
