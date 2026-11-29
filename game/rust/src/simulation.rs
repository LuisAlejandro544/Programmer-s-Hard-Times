//! Núcleo de simulación del juego "Programmer's Hard Times" expuesto a Godot 4.7.
//!
//! Propósito de este archivo:
//! - Proveer la clase `SimulationCore` para GDScript.
//! - Validar los límites de creación del personaje (máximo 50 puntos por atributo,
//!   7 atributos, control del presupuesto inicial).
//! - Calcular el avance de desarrollo y generación/corrección de bugs de forma determinista.
//! - Conectar con Lua 5.5.1 para evaluar juegos y servicios web con críticas estructuradas.

use godot::prelude::*;
use crate::lua_bridge::LuaRuntime;

pub const MAX_STAT_CAP: i32 = 50;
pub const INITIAL_STAT_BASE: i32 = 3;
pub const INITIAL_STAT_POOL: i32 = 24;

const EMBEDDED_CATALOG_LUA: &str = include_str!("../../godot/lua/catalog_1980s.lua");
const EMBEDDED_RULES_LUA: &str = include_str!("../../godot/lua/simulation_rules.lua");

#[derive(GodotClass)]
#[class(base=Node)]
pub struct SimulationCore {
    base: Base<Node>,
    lua: Option<LuaRuntime>,
}

#[godot_api]
impl INode for SimulationCore {
    fn init(base: Base<Node>) -> Self {
        let mut lua = LuaRuntime::new().ok();
        if let Some(rt) = lua.as_mut() {
            if let Err(err) = rt.load_scripts(EMBEDDED_CATALOG_LUA, EMBEDDED_RULES_LUA) {
                godot_error!("[SimulationCore] Error precargando Lua embebido: {}", err);
            }
        }
        Self { base, lua }
    }
}

#[godot_api]
impl SimulationCore {
    /// Carga los scripts Lua desde cadenas leídas por Godot (`FileAccess`), o usa los embebidos como respaldo.
    #[func]
    pub fn load_lua_scripts(&mut self, catalog_src: GString, rules_src: GString) -> bool {
        if self.lua.is_none() {
            self.lua = LuaRuntime::new().ok();
        }
        let cat_str = catalog_src.to_string();
        let rules_str = rules_src.to_string();
        let cat = if cat_str.trim().is_empty() { EMBEDDED_CATALOG_LUA } else { &cat_str };
        let rules = if rules_str.trim().is_empty() { EMBEDDED_RULES_LUA } else { &rules_str };

        if let Some(rt) = self.lua.as_mut() {
            match rt.load_scripts(cat, rules) {
                Ok(()) => true,
                Err(err) => {
                    godot_error!("[SimulationCore] {}", err);
                    false
                }
            }
        } else {
            false
        }
    }

    /// Devuelve el catálogo completo de 1984 (lenguajes, motores, temas, servidores) en JSON.
    #[func]
    pub fn get_catalog_json(&self) -> GString {
        match self.lua.as_ref() {
            Some(rt) => match rt.get_catalog_json() {
                Ok(json) => GString::from(&json),
                Err(err) => {
                    godot_error!("[SimulationCore] {}", err);
                    GString::from("{}")
                }
            },
            None => GString::from("{}"),
        }
    }

    /// Verifica que los 7 atributos iniciales respeten el mínimo base (3),
    /// el tope máximo (50) y el presupuesto de puntos inicial (24 asignables).
    #[func]
    pub fn validate_initial_stats(
        &self,
        design: i32,
        programming: i32,
        speed: i32,
        research: i32,
        bugfix: i32,
        systems: i32,
        product: i32,
    ) -> bool {
        let stats = [design, programming, speed, research, bugfix, systems, product];
        let mut sum = 0;
        for &s in &stats {
            if s < INITIAL_STAT_BASE || s > MAX_STAT_CAP {
                return false;
            }
            sum += s;
        }
        let max_total = INITIAL_STAT_BASE * 7 + INITIAL_STAT_POOL;
        sum <= max_total && sum >= INITIAL_STAT_BASE * 7
    }

    /// Calcula el progreso y los puntos acumulados por cada tick de desarrollo en el garaje.
    #[func]
    pub fn compute_dev_tick_json(
        &self,
        speed: i32,
        programming: i32,
        design: i32,
        systems: i32,
        product: i32,
        tick_index: i32,
    ) -> GString {
        // Velocidad determina cuánto avanza la barra por ciclo (entre 3.2% y 8.5%)
        let progress_delta = 3.0 + (speed.clamp(1, 50) as f64) * 0.11;
        let design_pts = 1 + (design.clamp(1, 50) / 8);
        let tech_pts = 1 + ((programming + systems).clamp(2, 100) / 14);
        let polish_pts = 1 + (product.clamp(1, 50) / 9);

        // Los bugs aparecen según complejidad técnica vs dominio de programación
        let bug_interval = (6 - (programming.clamp(1, 50) / 12)).max(2);
        let new_bugs = if tick_index > 0 && tick_index % bug_interval == 0 {
            1
        } else {
            0
        };

        let json = serde_json::json!({
            "progress_delta": progress_delta,
            "design_pts": design_pts,
            "tech_pts": tech_pts,
            "polish_pts": polish_pts,
            "new_bugs": new_bugs
        });
        GString::from(&json.to_string())
    }

    /// Evalúa el videojuego terminado mediante Lua 5.5.1 y retorna JSON con críticas 1-10 estrellas.
    #[func]
    pub fn evaluate_game_json(&self, payload_json: GString) -> GString {
        match self.lua.as_ref() {
            Some(rt) => match rt.call_eval_fn("evaluate_game", &payload_json.to_string()) {
                Ok(json) => GString::from(&json),
                Err(err) => {
                    godot_error!("[SimulationCore] {}", err);
                    GString::from("{\"error\":\"eval_failed\"}")
                }
            },
            None => GString::from("{\"error\":\"no_lua\"}"),
        }
    }

    /// Evalúa el servicio web terminado mediante Lua 5.5.1 y retorna JSON con calificación, usuarios y venta.
    #[func]
    pub fn evaluate_web_json(&self, payload_json: GString) -> GString {
        match self.lua.as_ref() {
            Some(rt) => match rt.call_eval_fn("evaluate_web", &payload_json.to_string()) {
                Ok(json) => GString::from(&json),
                Err(err) => {
                    godot_error!("[SimulationCore] {}", err);
                    GString::from("{\"error\":\"eval_failed\"}")
                }
            },
            None => GString::from("{\"error\":\"no_lua\"}"),
        }
    }

    /// Ejecuta cualquier función de simulación Lua (ej. `estimate_game_footprint`, `simulate_competitors_step`).
    #[func]
    pub fn call_lua_rule_json(&self, fn_name: GString, payload_json: GString) -> GString {
        match self.lua.as_ref() {
            Some(rt) => match rt.call_eval_fn(&fn_name.to_string(), &payload_json.to_string()) {
                Ok(json) => GString::from(&json),
                Err(err) => {
                    godot_error!("[SimulationCore] {}", err);
                    GString::from("{\"error\":\"lua_rule_failed\"}")
                }
            },
            None => GString::from("{\"error\":\"no_lua\"}"),
        }
    }

    /// Devuelve la versión embebida de Lua compilada en el núcleo Rust.
    #[func]
    pub fn get_lua_version(&self) -> GString {
        GString::from("Lua 5.5.1")
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lua_catalog_and_structured_critics_work_deterministically() {
        let catalog_src = include_str!("../../godot/lua/catalog_1980s.lua");
        let rules_src = include_str!("../../godot/lua/simulation_rules.lua");

        let mut rt = LuaRuntime::new().expect("Lua VM debe inicializarse");
        rt.load_scripts(catalog_src, rules_src)
            .expect("Scripts Lua 5.5.1 deben cargar sin errores");

        let cat_json = rt.get_catalog_json().expect("Catálogo debe serializarse");
        assert!(cat_json.contains("CommoBox 64"));
        assert!(cat_json.contains("ForjaBit Interactiva"));
        assert!(cat_json.contains("ScummScript 87"));
        assert!(cat_json.contains("ram_common_kb"));

        // Juego bien equilibrado (Estrategia + Espacio + sliders ideales + 0 bugs)
        let good_game = r#"{
            "genre_id": "estrategia",
            "topic_id": "espacio",
            "platform_id": "commobox_64",
            "framework_id": "spritecore_64",
            "slider_design": 8,
            "slider_tech": 8,
            "slider_sound_art": 3,
            "slider_polish": 5,
            "unfixed_bugs": 0,
            "fixed_bugs": 3,
            "equipped_techs": ["tech_rle_compress"],
            "stats": { "design": 14, "programming": 14, "systems": 12, "product": 8, "research": 8 }
        }"#;

        // Juego mal equilibrado y pesado para CommoBox 64 (Irreal Engine en máquina 8-bit)
        let heavy_bad_game = r#"{
            "genre_id": "aventura",
            "topic_id": "carreras",
            "platform_id": "commobox_64",
            "framework_id": "irreal_98",
            "slider_design": 2,
            "slider_tech": 10,
            "slider_sound_art": 10,
            "slider_polish": 2,
            "unfixed_bugs": 6,
            "fixed_bugs": 0,
            "equipped_techs": ["tech_cd_audio"],
            "stats": { "design": 4, "programming": 4, "systems": 4, "product": 4, "research": 4 }
        }"#;

        let good_res: serde_json::Value =
            serde_json::from_str(&rt.call_eval_fn("evaluate_game", good_game).unwrap()).unwrap();
        let bad_res: serde_json::Value =
            serde_json::from_str(&rt.call_eval_fn("evaluate_game", heavy_bad_game).unwrap()).unwrap();

        let good_stars = good_res["average_stars"].as_f64().unwrap();
        let bad_stars = bad_res["average_stars"].as_f64().unwrap();

        assert!(good_stars >= 6.5 && good_stars <= 10.0, "good_stars={good_stars}");
        assert!(bad_stars >= 1.0 && bad_stars < good_stars - 2.5, "bad_stars={bad_stars}");
        assert_eq!(good_res["critics"].as_array().unwrap().len(), 4);
        assert_eq!(good_res["footprint"]["fits_common_ram"].as_bool().unwrap(), true);
        assert_eq!(bad_res["footprint"]["fits_max_ram"].as_bool().unwrap(), false);
        assert!(good_res["stat_xp_gains"]["design"].as_f64().unwrap() > 0.1);
        assert!(good_res["stat_xp_gains"]["bugfix"].as_f64().unwrap() > 0.1);

        // Evaluación Web
        let web_payload = r#"{
            "category_id": "tienda",
            "topic_id": "comercio",
            "stack_id": "netpage_builder",
            "server_id": "dedicated_sql",
            "slider_backend": 6,
            "slider_ux": 6,
            "slider_security": 8,
            "slider_perf": 4,
            "unfixed_bugs": 0,
            "fixed_bugs": 2,
            "equipped_techs": ["wtech_static_cache"],
            "stats": { "design": 10, "programming": 12, "systems": 14, "product": 8, "research": 8 }
        }"#;
        let web_res: serde_json::Value =
            serde_json::from_str(&rt.call_eval_fn("evaluate_web", web_payload).unwrap()).unwrap();
        assert!(web_res["average_stars"].as_f64().unwrap() >= 6.0);
        assert!(web_res["buyout_price"].as_i64().unwrap() > 400);
        assert!(web_res["stat_xp_gains"]["systems"].as_f64().unwrap() > 0.1);

        // Competidores: lanzamientos y capital estimado distinto al real
        let comp_payload = r#"{ "year": 1986, "weeks_passed": 12, "competitors": [] }"#;
        let comp_res: serde_json::Value =
            serde_json::from_str(&rt.call_eval_fn("simulate_competitors_step", comp_payload).unwrap()).unwrap();
        let comps = comp_res["competitors"].as_array().unwrap();
        assert!(!comps.is_empty());
        assert!(!comp_res["new_releases"].as_array().unwrap().is_empty());
        for c in comps {
            let real_c = c["real_capital"].as_i64().unwrap();
            let est_c = c["estimated_capital"].as_i64().unwrap();
            assert_ne!(real_c, est_c, "El capital estimado no debe ser idéntico al real");
        }
    }

    #[test]
    fn pixel_buffers_and_logos_have_expected_rgba_sizes() {
        let ch = crate::pixel_art::build_character_rgba(0, 1, 2, 3, 1, 1);
        assert_eq!(ch.len(), 32 * 32 * 4);

        let garage = crate::pixel_art::build_garage_rgba(true, 3);
        assert_eq!(garage.len(), 320 * 180 * 4);

        let emblem = crate::pixel_art::build_emblem_rgba();
        assert_eq!(emblem.len(), 48 * 48 * 4);

        let bug = crate::pixel_art::build_bug_rgba(0);
        assert_eq!(bug.len(), 16 * 16 * 4);

        for logo_id in [
            "comp_bitforge",
            "comp_starline",
            "comp_nexored",
            "fw_spritecore",
            "fw_scummscript",
            "fw_irreal",
            "plat_commobox64",
            "plat_pc486",
            "weblogo_globe",
            "weblogo_shop",
            "unknown_fallback",
        ] {
            let logo = crate::pixel_logos::build_logo_rgba(logo_id);
            assert_eq!(logo.len(), 24 * 24 * 4, "Logo {logo_id} tamaño inválido");
        }
    }
}
