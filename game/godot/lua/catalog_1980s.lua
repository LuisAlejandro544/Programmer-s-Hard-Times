-- Catálogo base de datos y balance para "Programmer's Hard Times" (Era inicial: 1984).
-- Propósito: Definir lenguajes expertos, motores/frameworks de juegos, stacks web,
-- plataformas, géneros, temas, compatibilidades y servidores ejecutados desde Rust vía Lua 5.5.1.

local M = {}

M.STARTING_CAPITAL = 2500
M.MONTHLY_GARAGE_RENT = 150
M.MAX_STAT_CAP = 50
M.INITIAL_STAT_BASE = 3
M.INITIAL_STAT_POINTS = 24
M.SLIDER_BUDGET = 24

M.LANGUAGES = {
  {
    id = "asm6502",
    name = "Ensamblador 6502",
    specialty = "game",
    framework_id = "spritecore_64",
    framework_name = "SpriteCore 64",
    era = "1984",
    desc = "Domina registros y sprites de 8 bits. Permite crear videojuegos desde el día 1 en CommoBox 64."
  },
  {
    id = "basic_retro",
    name = "BASIC Retro",
    specialty = "game",
    framework_id = "rasterkit_80",
    framework_name = "RasterKit 80",
    era = "1984",
    desc = "Lenguaje clásico de oficina casera. Equilibrado para prototipar videojuegos de forma ágil."
  },
  {
    id = "c_classic",
    name = "C Clásico (K&R)",
    specialty = "game",
    framework_id = "cforge_80s",
    framework_name = "C-Forge 80s",
    era = "1984",
    desc = "Portabilidad y alto rendimiento para videojuegos en CommoBox 64 y PC-88 Clásica."
  },
  {
    id = "cgi_hyper",
    name = "HyperScript / CGI",
    specialty = "web",
    framework_id = "hyperserve_cgi",
    framework_name = "HyperServe CGI",
    era = "1984",
    desc = "Especialidad en servicios en red tempranos. Desbloquea creación de webs y portales desde el inicio."
  },
  {
    id = "pascal_net",
    name = "Pascal NetScript",
    specialty = "web",
    framework_id = "netpage_builder",
    framework_name = "NetPage Builder",
    era = "1984",
    desc = "Estructuras robustas para sitios web, foros y bases de datos comerciales."
  }
}

M.GAME_FRAMEWORKS = {
  { id = "spritecore_64", name = "SpriteCore 64", cost = 0, tech_bonus = 1.15, speed_bonus = 1.0, locked = false, note = "Motor nativo de sprites para 8 bits." },
  { id = "rasterkit_80", name = "RasterKit 80", cost = 0, tech_bonus = 1.0, speed_bonus = 1.15, locked = false, note = "Iteración rápida, ideal para diseño y pruebas." },
  { id = "cforge_80s", name = "C-Forge 80s", cost = 0, tech_bonus = 1.20, speed_bonus = 0.95, locked = false, note = "Motor estructurado para sistemas complejos." },
  { id = "pocket_2d", name = "PocketEngine 2D (Móvil)", cost = 1500, tech_bonus = 1.35, speed_bonus = 1.1, locked = true, note = "Se desbloqueará más adelante al avanzar de década." }
}

M.WEB_STACKS = {
  { id = "hyperserve_cgi", name = "HyperServe CGI", cost = 0, perf_bonus = 1.15, db_bonus = 0.95, locked = false, note = "Rápido para portales y herramientas ligeras." },
  { id = "netpage_builder", name = "NetPage Builder", cost = 0, perf_bonus = 1.0, db_bonus = 1.20, locked = false, note = "Ideal para tiendas, foros y bases de datos." }
}

M.PLATFORMS = {
  { id = "commobox_64", name = "CommoBox 64", license_cost = 0, market_share = 0.65, price_per_unit = 18, note = "Reina indiscutible de 1984 frente a las PC tradicionales." },
  { id = "pc88_classic", name = "PC-88 Clásica", license_cost = 200, market_share = 0.35, price_per_unit = 26, note = "Menos unidades vendidas, pero mayor margen por copia." }
}

-- Perfiles ideales de distribución (de un presupuesto total de 24 puntos entre 4 fases)
M.GAME_GENRES = {
  { id = "plataformas", name = "Plataformas", ideal = { design = 7, tech = 6, sound_art = 7, polish = 4 } },
  { id = "aventura", name = "Aventura", ideal = { design = 8, tech = 4, sound_art = 8, polish = 4 } },
  { id = "estrategia", name = "Estrategia", ideal = { design = 8, tech = 8, sound_art = 3, polish = 5 } },
  { id = "puzzle", name = "Puzzle", ideal = { design = 9, tech = 5, sound_art = 4, polish = 6 } },
  { id = "arcade", name = "Arcade", ideal = { design = 5, tech = 7, sound_art = 6, polish = 6 } },
  { id = "simulacion", name = "Simulación", ideal = { design = 7, tech = 9, sound_art = 3, polish = 5 } }
}

M.GAME_TOPICS = {
  { id = "espacio", name = "Espacio" },
  { id = "fantasia", name = "Fantasía" },
  { id = "piratas", name = "Piratas" },
  { id = "ciberpunk", name = "Ciberpunk" },
  { id = "carreras", name = "Carreras" },
  { id = "misterio", name = "Misterio" },
  { id = "vida_diaria", name = "Vida Diaria" }
}

-- Matriz explícita de sinergia Género + Tema (determinista, no aleatoria)
M.TOPIC_GENRE_SYNERGY = {
  espacio     = { plataformas = 0.95, aventura = 1.05, estrategia = 1.30, puzzle = 0.90, arcade = 1.25, simulacion = 1.25 },
  fantasia    = { plataformas = 1.20, aventura = 1.30, estrategia = 1.20, puzzle = 0.90, arcade = 0.95, simulacion = 0.85 },
  piratas     = { plataformas = 1.15, aventura = 1.25, estrategia = 1.15, puzzle = 0.85, arcade = 1.00, simulacion = 1.00 },
  ciberpunk   = { plataformas = 1.00, aventura = 1.25, estrategia = 1.15, puzzle = 1.05, arcade = 1.10, simulacion = 1.20 },
  carreras    = { plataformas = 0.75, aventura = 0.65, estrategia = 0.85, puzzle = 0.75, arcade = 1.30, simulacion = 1.25 },
  misterio    = { plataformas = 0.85, aventura = 1.30, estrategia = 1.00, puzzle = 1.25, arcade = 0.80, simulacion = 0.90 },
  vida_diaria = { plataformas = 0.80, aventura = 1.00, estrategia = 0.95, puzzle = 1.15, arcade = 0.75, simulacion = 1.30 }
}

M.WEB_CATEGORIES = {
  { id = "portal", name = "Portal Informativo", ideal = { backend = 5, ux = 8, security = 4, perf = 7 } },
  { id = "foro", name = "Foro / Comunidad", ideal = { backend = 7, ux = 6, security = 6, perf = 5 } },
  { id = "tienda", name = "Catálogo / Tienda", ideal = { backend = 6, ux = 6, security = 8, perf = 4 } },
  { id = "herramienta", name = "Herramienta Online", ideal = { backend = 8, ux = 5, security = 5, perf = 6 } },
  { id = "minijuego_web", name = "Juego Web", ideal = { backend = 5, ux = 8, security = 3, perf = 8 } }
}

M.WEB_TOPICS = {
  { id = "tecnologia", name = "Tecnología" },
  { id = "videojuegos", name = "Videojuegos" },
  { id = "finanzas", name = "Finanzas" },
  { id = "educacion", name = "Educación" },
  { id = "noticias", name = "Noticias" },
  { id = "comercio", name = "Comercio" },
  { id = "entretenimiento", name = "Entretenimiento" }
}

M.WEB_SYNERGY = {
  tecnologia      = { portal = 1.20, foro = 1.30, tienda = 1.10, herramienta = 1.25, minijuego_web = 0.95 },
  videojuegos     = { portal = 1.20, foro = 1.30, tienda = 1.05, herramienta = 0.90, minijuego_web = 1.30 },
  finanzas        = { portal = 1.15, foro = 0.95, tienda = 1.15, herramienta = 1.30, minijuego_web = 0.70 },
  educacion       = { portal = 1.25, foro = 1.10, tienda = 0.80, herramienta = 1.25, minijuego_web = 1.05 },
  noticias        = { portal = 1.30, foro = 1.10, tienda = 0.75, herramienta = 0.85, minijuego_web = 0.80 },
  comercio        = { portal = 0.90, foro = 0.85, tienda = 1.35, herramienta = 1.05, minijuego_web = 0.75 },
  entretenimiento = { portal = 1.15, foro = 1.20, tienda = 0.95, herramienta = 0.85, minijuego_web = 1.30 }
}

M.SERVER_TIERS = {
  { id = "garage_local", name = "Servidor Casero (Garaje)", monthly_cost = 0, capacity = 180, db_bonus = 0.0, reliability = 0.78, note = "Sin costo mensual, pero capacidad muy limitada." },
  { id = "dedicated_basic", name = "Servidor Dedicado Básico", monthly_cost = 120, capacity = 1600, db_bonus = 0.6, reliability = 0.90, note = "Buena estabilidad para portales y foros crecientes." },
  { id = "dedicated_sql", name = "Servidor + Base de Datos SQL", monthly_cost = 240, capacity = 6500, db_bonus = 1.3, reliability = 0.98, note = "Alta capacidad transaccional, ideal para tiendas y herramientas." }
}

M.LOADING_TIPS = {
  "En 1984, la CommoBox 64 domina los hogares mientras las PC intentan alcanzarla.",
  "Cada género necesita un equilibrio distinto: un Puzzle exige más Diseño que Sonido.",
  "Los bugs que no corrijas antes del lanzamiento castigarán directamente las críticas.",
  "Si eliges una tecnología web al inicio, puedes generar ingresos mensuales o vender tus webs.",
  "Una base de datos dedicada evita caídas cuando tu servicio web gana miles de usuarios."
}

function get_catalog()
  return M
end

return M
