//! Puente embebido entre Rust y Lua 5.5.1 mediante `mlua`.
//!
//! Propósito de este archivo:
//! - Inicializar una máquina virtual Lua 5.5.1 aislada y segura.
//! - Cargar los scripts `.lua` pasados desde Godot (compatible con `.pck` en Android).
//! - Ejecutar las funciones Lua `get_catalog`, `evaluate_game` y `evaluate_web`
//!   y serializar los resultados a JSON limpio para Godot/GDScript.

use mlua::{Lua, LuaSerdeExt, Value};
use serde_json::Value as JsonValue;

pub struct LuaRuntime {
    lua: Lua,
    loaded: bool,
}

impl LuaRuntime {
    pub fn new() -> Result<Self, String> {
        let lua = Lua::new();
        Ok(Self {
            lua,
            loaded: false,
        })
    }

    /// Carga los scripts de catálogo y reglas en la VM Lua 5.5.1.
    pub fn load_scripts(&mut self, catalog_src: &str, rules_src: &str) -> Result<(), String> {
        self.lua
            .load(catalog_src)
            .set_name("catalog_1980s.lua")
            .exec()
            .map_err(|e| format!("Error cargando catalog_1980s.lua: {e}"))?;

        self.lua
            .load(rules_src)
            .set_name("simulation_rules.lua")
            .exec()
            .map_err(|e| format!("Error cargando simulation_rules.lua: {e}"))?;

        self.loaded = true;
        Ok(())
    }

    pub fn is_loaded(&self) -> bool {
        self.loaded
    }

    /// Devuelve todo el catálogo de datos de 1984 en formato JSON.
    pub fn get_catalog_json(&self) -> Result<String, String> {
        if !self.loaded {
            return Err("Los scripts Lua aún no han sido cargados.".to_string());
        }
        let globals = self.lua.globals();
        let func: mlua::Function = globals
            .get("get_catalog")
            .map_err(|e| format!("Falta get_catalog en Lua: {e}"))?;
        let val: Value = func
            .call(())
            .map_err(|e| format!("Error ejecutando get_catalog: {e}"))?;
        let json_val: JsonValue = serde_json::to_value(&val)
            .map_err(|e| format!("Error serializando catálogo Lua a JSON: {e}"))?;
        serde_json::to_string(&json_val)
            .map_err(|e| format!("Error convirtiendo catálogo a String JSON: {e}"))
    }

    /// Ejecuta `evaluate_game(input)` o `evaluate_web(input)` en Lua 5.5.1.
    pub fn call_eval_fn(&self, fn_name: &str, input_json: &str) -> Result<String, String> {
        if !self.loaded {
            return Err("Los scripts Lua aún no han sido cargados.".to_string());
        }
        let parsed: JsonValue = serde_json::from_str(input_json)
            .map_err(|e| format!("JSON de entrada inválido para {fn_name}: {e}"))?;
        let lua_input = self
            .lua
            .to_value(&parsed)
            .map_err(|e| format!("Error convirtiendo JSON a tabla Lua: {e}"))?;

        let globals = self.lua.globals();
        let func: mlua::Function = globals
            .get(fn_name)
            .map_err(|e| format!("Falta función {fn_name} en Lua: {e}"))?;
        let out_val: Value = func
            .call(lua_input)
            .map_err(|e| format!("Error ejecutando {fn_name} en Lua: {e}"))?;
        let out_json: JsonValue = serde_json::to_value(&out_val)
            .map_err(|e| format!("Error serializando salida de {fn_name}: {e}"))?;
        serde_json::to_string(&out_json)
            .map_err(|e| format!("Error finalizando JSON de {fn_name}: {e}"))
    }
}
