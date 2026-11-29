-- Catálogo maestro de datos y balance para "Programmer's Hard Times" (1984 en adelante).
-- Propósito: Definir lenguajes, motores de época con logos, plataformas con hardware detallado
-- (CPU, GPU, RAM común/máxima, almacenamiento común/máximo), temas investigables, tecnologías
-- para motores/webs, logos web y empresas competidoras con nombres inventados.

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

-- Motores populares por época (nombres seguros inventados o equivalentes sin riesgo de marca + logo Pixel Art)
M.GAME_FRAMEWORKS = {
  {
    id = "spritecore_64",
    name = "SpriteCore 64",
    logo_id = "fw_spritecore",
    cost = 0,
    unlock_year = 1984,
    research_cost = 300,
    research_weeks = 2,
    tech_bonus = 1.12,
    speed_bonus = 1.0,
    base_size_kb = 48,
    base_ram_kb = 32,
    base_cpu = 8,
    base_gpu = 6,
    tech_slots = 3,
    locked = false,
    note = "Motor nativo de sprites de 8 bits muy ligero y popular en 1984."
  },
  {
    id = "rasterkit_80",
    name = "RasterKit 80",
    logo_id = "fw_rasterkit",
    cost = 0,
    unlock_year = 1984,
    research_cost = 300,
    research_weeks = 2,
    tech_bonus = 1.04,
    speed_bonus = 1.15,
    base_size_kb = 62,
    base_ram_kb = 44,
    base_cpu = 10,
    base_gpu = 8,
    tech_slots = 3,
    locked = false,
    note = "Iteración rápida, ideal para prototipos y juegos arcade/puzzle."
  },
  {
    id = "cforge_80s",
    name = "C-Forge 80s",
    logo_id = "fw_cforge",
    cost = 0,
    unlock_year = 1984,
    research_cost = 380,
    research_weeks = 3,
    tech_bonus = 1.18,
    speed_bonus = 0.96,
    base_size_kb = 74,
    base_ram_kb = 52,
    base_cpu = 14,
    base_gpu = 9,
    tech_slots = 4,
    locked = false,
    note = "Motor estructurado en C para sistemas complejos y portables."
  },
  {
    id = "scummscript_87",
    name = "ScummScript 87",
    logo_id = "fw_scummscript",
    cost = 250,
    unlock_year = 1987,
    research_cost = 650,
    research_weeks = 3,
    tech_bonus = 1.24,
    speed_bonus = 1.08,
    base_size_kb = 220,
    base_ram_kb = 240,
    base_cpu = 24,
    base_gpu = 22,
    tech_slots = 4,
    locked = true,
    note = "Famoso motor de aventuras gráficas y narrativa por verbos y escenas."
  },
  {
    id = "raycore_93",
    name = "RayCore 3D",
    logo_id = "fw_raycore",
    cost = 600,
    unlock_year = 1993,
    research_cost = 1400,
    research_weeks = 4,
    tech_bonus = 1.32,
    speed_bonus = 1.02,
    base_size_kb = 2400,
    base_ram_kb = 2400,
    base_cpu = 85,
    base_gpu = 65,
    tech_slots = 5,
    locked = true,
    note = "Motor legendario de pasillos 2.5D/3D a gran velocidad en PC."
  },
  {
    id = "pixelrpg_95",
    name = "PixelRPG Studio",
    logo_id = "fw_pixelrpg",
    cost = 400,
    unlock_year = 1995,
    research_cost = 1200,
    research_weeks = 4,
    tech_bonus = 1.28,
    speed_bonus = 1.14,
    base_size_kb = 4800,
    base_ram_kb = 3200,
    base_cpu = 70,
    base_gpu = 55,
    tech_slots = 5,
    locked = true,
    note = "Herramienta muy querida para crear mundos RPG con eventos y combates."
  },
  {
    id = "irreal_98",
    name = "Irreal Engine 98",
    logo_id = "fw_irreal",
    cost = 1100,
    unlock_year = 1998,
    research_cost = 2400,
    research_weeks = 5,
    tech_bonus = 1.42,
    speed_bonus = 0.98,
    base_size_kb = 38000,
    base_ram_kb = 20000,
    base_cpu = 260,
    base_gpu = 220,
    tech_slots = 6,
    locked = true,
    note = "Potente motor 3D de nueva generación con iluminación avanzada."
  },
  {
    id = "spritemaker_99",
    name = "SpriteMaker 99",
    logo_id = "fw_spritemaker",
    cost = 500,
    unlock_year = 1999,
    research_cost = 1500,
    research_weeks = 3,
    tech_bonus = 1.30,
    speed_bonus = 1.22,
    base_size_kb = 9500,
    base_ram_kb = 12000,
    base_cpu = 130,
    base_gpu = 110,
    tech_slots = 5,
    locked = true,
    note = "Motor ágil muy popular entre estudios independientes 2D."
  },
  {
    id = "pocket_2d",
    name = "PocketEngine 2D",
    logo_id = "fw_pocket2d",
    cost = 900,
    unlock_year = 2004,
    research_cost = 2200,
    research_weeks = 4,
    tech_bonus = 1.38,
    speed_bonus = 1.12,
    base_size_kb = 14000,
    base_ram_kb = 24000,
    base_cpu = 220,
    base_gpu = 180,
    tech_slots = 6,
    locked = true,
    note = "Motor táctil optimizado para la nueva ola de teléfonos móviles."
  }
}

M.WEB_STACKS = {
  {
    id = "hyperserve_cgi",
    name = "HyperServe CGI",
    logo_id = "web_hyperserve",
    cost = 0,
    unlock_year = 1984,
    research_cost = 300,
    research_weeks = 2,
    perf_bonus = 1.15,
    db_bonus = 0.95,
    tech_slots = 3,
    locked = false,
    note = "Rápido para portales y herramientas ligeras por red."
  },
  {
    id = "netpage_builder",
    name = "NetPage Builder",
    logo_id = "web_netpage",
    cost = 0,
    unlock_year = 1984,
    research_cost = 350,
    research_weeks = 2,
    perf_bonus = 1.02,
    db_bonus = 1.20,
    tech_slots = 3,
    locked = false,
    note = "Ideal para tiendas, foros y bases de datos estructuradas."
  },
  {
    id = "hyperphp_95",
    name = "HyperPHP 95",
    logo_id = "web_hyperphp",
    cost = 250,
    unlock_year = 1995,
    research_cost = 950,
    research_weeks = 3,
    perf_bonus = 1.22,
    db_bonus = 1.28,
    tech_slots = 4,
    locked = true,
    note = "Stack dinámico muy popular en la expansión web de los 90."
  },
  {
    id = "nodewave_05",
    name = "NodeWave JS",
    logo_id = "web_nodewave",
    cost = 500,
    unlock_year = 2005,
    research_cost = 1900,
    research_weeks = 4,
    perf_bonus = 1.38,
    db_bonus = 1.32,
    tech_slots = 5,
    locked = true,
    note = "Arquitectura web moderna orientada a eventos y tiempo real."
  }
}

-- Plataformas de hardware por época con CPU, GPU, RAM común/máxima y Almacenamiento común/máximo (en KB)
M.PLATFORMS = {
  {
    id = "commobox_64",
    name = "CommoBox 64",
    logo_id = "plat_commobox64",
    release_year = 1984,
    category = "PC Casera 8-bit",
    license_cost = 0,
    market_share = 0.65,
    price_per_unit = 18,
    cpu_label = "8-bit @ 1.0 MHz",
    cpu_max_power = 28,
    gpu_label = "Chip VIC-II 16 colores (Sin 3D)",
    gpu_max_power = 22,
    ram_common_kb = 64,
    ram_max_kb = 64,
    storage_common_kb = 170,
    storage_max_kb = 340,
    note = "Reina de 1984: casi todos tienen 64 KB de RAM y casete/disquete de 170 KB."
  },
  {
    id = "pc88_classic",
    name = "PC-88 Clásica",
    logo_id = "plat_pc88",
    release_year = 1984,
    category = "PC Oficina",
    license_cost = 200,
    market_share = 0.35,
    price_per_unit = 26,
    cpu_label = "8/16-bit @ 4.7 MHz",
    cpu_max_power = 48,
    gpu_label = "Adaptador CGA/EGA básico",
    gpu_max_power = 36,
    ram_common_kb = 256,
    ram_max_kb = 640,
    storage_common_kb = 360,
    storage_max_kb = 720,
    note = "Mayor margen por copia; los usuarios comunes suelen tener 256 KB de RAM."
  },
  {
    id = "amigo_500",
    name = "Amigo 500",
    logo_id = "plat_amigo500",
    release_year = 1987,
    category = "PC Multimedia 16-bit",
    license_cost = 450,
    market_share = 0.55,
    price_per_unit = 29,
    cpu_label = "16-bit @ 7.1 MHz",
    cpu_max_power = 85,
    gpu_label = "Blitter 2D + Audio Estéreo",
    gpu_max_power = 78,
    ram_common_kb = 512,
    ram_max_kb = 1024,
    storage_common_kb = 880,
    storage_max_kb = 1760,
    note = "Estrella multimedia de fines de los 80: 512 KB de RAM típicos y disquete 880 KB."
  },
  {
    id = "pc_486_dx",
    name = "PC-486 DX",
    logo_id = "plat_pc486",
    release_year = 1991,
    category = "PC Compatible 32-bit",
    license_cost = 650,
    market_share = 0.62,
    price_per_unit = 34,
    cpu_label = "32-bit @ 33 MHz",
    cpu_max_power = 190,
    gpu_label = "SVGA 256 colores (2D rápida)",
    gpu_max_power = 150,
    ram_common_kb = 4096,
    ram_max_kb = 16384,
    storage_common_kb = 40960,
    storage_max_kb = 122880,
    note = "Salto a 32 bits: la mayoría usa 4 MB de RAM y discos de 40 MB."
  },
  {
    id = "playsphere_1",
    name = "PlaySphere 1",
    logo_id = "plat_playsphere1",
    release_year = 1994,
    category = "Consola CD 3D",
    license_cost = 1200,
    market_share = 0.72,
    price_per_unit = 38,
    cpu_label = "RISC 32-bit @ 33.8 MHz",
    cpu_max_power = 240,
    gpu_label = "GPU Poligonal 3D dedicada",
    gpu_max_power = 260,
    ram_common_kb = 2048,
    ram_max_kb = 2048,
    storage_common_kb = 650000,
    storage_max_kb = 700000,
    note = "Memoria fija de 2 MB pero enorme almacenamiento en CD-ROM de 650 MB."
  },
  {
    id = "pc_pentium_98",
    name = "PC Pentia II-98",
    logo_id = "plat_pentium98",
    release_year = 1998,
    category = "PC 3D Avanzada",
    license_cost = 800,
    market_share = 0.68,
    price_per_unit = 42,
    cpu_label = "Pentia @ 350 MHz",
    cpu_max_power = 480,
    gpu_label = "Aceleradora 3D 16 MB",
    gpu_max_power = 450,
    ram_common_kb = 32768,
    ram_max_kb = 131072,
    storage_common_kb = 2048000,
    storage_max_kb = 6144000,
    note = "Era dorada del 3D en PC: 32 MB RAM comunes y discos de 2 GB."
  },
  {
    id = "pocketphone_07",
    name = "PocketPhone Touch",
    logo_id = "plat_pocketphone",
    release_year = 2007,
    category = "Móvil Táctil",
    license_cost = 500,
    market_share = 0.80,
    price_per_unit = 14,
    cpu_label = "ARM @ 412 MHz",
    cpu_max_power = 540,
    gpu_label = "GPU Móvil ES 1.1",
    gpu_max_power = 480,
    ram_common_kb = 131072,
    ram_max_kb = 262144,
    storage_common_kb = 4096000,
    storage_max_kb = 8192000,
    note = "Mercado móvil masivo: la optimización de peso y batería es clave."
  }
}

M.GAME_GENRES = {
  { id = "plataformas", name = "Plataformas", ideal = { design = 7, tech = 6, sound_art = 7, polish = 4 } },
  { id = "aventura", name = "Aventura", ideal = { design = 8, tech = 4, sound_art = 8, polish = 4 } },
  { id = "estrategia", name = "Estrategia", ideal = { design = 8, tech = 8, sound_art = 3, polish = 5 } },
  { id = "puzzle", name = "Puzzle", ideal = { design = 9, tech = 5, sound_art = 4, polish = 6 } },
  { id = "arcade", name = "Arcade", ideal = { design = 5, tech = 7, sound_art = 6, polish = 6 } },
  { id = "simulacion", name = "Simulación", ideal = { design = 7, tech = 9, sound_art = 3, polish = 5 } }
}

M.GAME_TOPICS = {
  { id = "espacio", name = "Espacio", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "fantasia", name = "Fantasía", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "piratas", name = "Piratas", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "ciberpunk", name = "Ciberpunk", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "carreras", name = "Carreras", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "misterio", name = "Misterio", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "vida_diaria", name = "Vida Diaria", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  -- Temas investigables
  { id = "detectives", name = "Detectives", unlocked = false, research_cost = 250, research_weeks = 1, era_year = 1984 },
  { id = "artes_marciales", name = "Artes Marciales", unlocked = false, research_cost = 300, research_weeks = 1, era_year = 1984 },
  { id = "steampunk", name = "Steampunk", unlocked = false, research_cost = 420, research_weeks = 2, era_year = 1985 },
  { id = "superheroes", name = "Superhéroes", unlocked = false, research_cost = 480, research_weeks = 2, era_year = 1986 },
  { id = "survival_horror", name = "Survival Horror", unlocked = false, research_cost = 620, research_weeks = 2, era_year = 1988 },
  { id = "zombis", name = "Zombis", unlocked = false, research_cost = 550, research_weeks = 2, era_year = 1988 },
  { id = "deportes_extremos", name = "Deportes Extremos", unlocked = false, research_cost = 580, research_weeks = 2, era_year = 1990 },
  { id = "colonias_espaciales", name = "Colonias Espaciales", unlocked = false, research_cost = 700, research_weeks = 2, era_year = 1991 }
}

M.TOPIC_GENRE_SYNERGY = {
  espacio             = { plataformas = 0.95, aventura = 1.05, estrategia = 1.30, puzzle = 0.90, arcade = 1.25, simulacion = 1.25 },
  fantasia            = { plataformas = 1.20, aventura = 1.30, estrategia = 1.20, puzzle = 0.90, arcade = 0.95, simulacion = 0.85 },
  piratas             = { plataformas = 1.15, aventura = 1.25, estrategia = 1.15, puzzle = 0.85, arcade = 1.00, simulacion = 1.00 },
  ciberpunk           = { plataformas = 1.00, aventura = 1.25, estrategia = 1.15, puzzle = 1.05, arcade = 1.10, simulacion = 1.20 },
  carreras            = { plataformas = 0.75, aventura = 0.65, estrategia = 0.85, puzzle = 0.75, arcade = 1.30, simulacion = 1.25 },
  misterio            = { plataformas = 0.85, aventura = 1.30, estrategia = 1.00, puzzle = 1.25, arcade = 0.80, simulacion = 0.90 },
  vida_diaria         = { plataformas = 0.80, aventura = 1.00, estrategia = 0.95, puzzle = 1.15, arcade = 0.75, simulacion = 1.30 },
  detectives          = { plataformas = 0.80, aventura = 1.32, estrategia = 1.05, puzzle = 1.28, arcade = 0.85, simulacion = 1.00 },
  artes_marciales     = { plataformas = 1.22, aventura = 1.00, estrategia = 0.85, puzzle = 0.75, arcade = 1.32, simulacion = 0.95 },
  steampunk           = { plataformas = 1.18, aventura = 1.26, estrategia = 1.22, puzzle = 1.10, arcade = 1.05, simulacion = 1.15 },
  superheroes         = { plataformas = 1.28, aventura = 1.12, estrategia = 1.05, puzzle = 0.85, arcade = 1.30, simulacion = 0.90 },
  survival_horror     = { plataformas = 0.90, aventura = 1.34, estrategia = 0.95, puzzle = 1.22, arcade = 1.05, simulacion = 0.95 },
  zombis              = { plataformas = 1.10, aventura = 1.15, estrategia = 1.22, puzzle = 0.90, arcade = 1.30, simulacion = 1.05 },
  deportes_extremos   = { plataformas = 1.05, aventura = 0.70, estrategia = 0.85, puzzle = 0.75, arcade = 1.34, simulacion = 1.25 },
  colonias_espaciales = { plataformas = 0.85, aventura = 1.05, estrategia = 1.34, puzzle = 1.00, arcade = 0.95, simulacion = 1.35 }
}

M.WEB_CATEGORIES = {
  { id = "portal", name = "Portal Informativo", ideal = { backend = 5, ux = 8, security = 4, perf = 7 } },
  { id = "foro", name = "Foro / Comunidad", ideal = { backend = 7, ux = 6, security = 6, perf = 5 } },
  { id = "tienda", name = "Catálogo / Tienda", ideal = { backend = 6, ux = 6, security = 8, perf = 4 } },
  { id = "herramienta", name = "Herramienta Online", ideal = { backend = 8, ux = 5, security = 5, perf = 6 } },
  { id = "minijuego_web", name = "Juego Web", ideal = { backend = 5, ux = 8, security = 3, perf = 8 } }
}

M.WEB_TOPICS = {
  { id = "tecnologia", name = "Tecnología", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "videojuegos", name = "Videojuegos", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "finanzas", name = "Finanzas", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "educacion", name = "Educación", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "noticias", name = "Noticias", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "comercio", name = "Comercio", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  { id = "entretenimiento", name = "Entretenimiento", unlocked = true, research_cost = 0, research_weeks = 0, era_year = 1984 },
  -- Temas web investigables
  { id = "red_social", name = "Red Social", unlocked = false, research_cost = 350, research_weeks = 2, era_year = 1984 },
  { id = "buscador_web", name = "Buscador Web", unlocked = false, research_cost = 450, research_weeks = 2, era_year = 1986 },
  { id = "musica_digital", name = "Música Digital", unlocked = false, research_cost = 520, research_weeks = 2, era_year = 1988 },
  { id = "banca_online", name = "Banca Online", unlocked = false, research_cost = 680, research_weeks = 2, era_year = 1990 },
  { id = "ciberseguridad", name = "Ciberseguridad", unlocked = false, research_cost = 640, research_weeks = 2, era_year = 1991 },
  { id = "streaming_video", name = "Streaming Video", unlocked = false, research_cost = 850, research_weeks = 3, era_year = 1995 }
}

M.WEB_SYNERGY = {
  tecnologia      = { portal = 1.20, foro = 1.30, tienda = 1.10, herramienta = 1.25, minijuego_web = 0.95 },
  videojuegos     = { portal = 1.20, foro = 1.30, tienda = 1.05, herramienta = 0.90, minijuego_web = 1.30 },
  finanzas        = { portal = 1.15, foro = 0.95, tienda = 1.15, herramienta = 1.30, minijuego_web = 0.70 },
  educacion       = { portal = 1.25, foro = 1.10, tienda = 0.80, herramienta = 1.25, minijuego_web = 1.05 },
  noticias        = { portal = 1.30, foro = 1.10, tienda = 0.75, herramienta = 0.85, minijuego_web = 0.80 },
  comercio        = { portal = 0.90, foro = 0.85, tienda = 1.35, herramienta = 1.05, minijuego_web = 0.75 },
  entretenimiento = { portal = 1.15, foro = 1.20, tienda = 0.95, herramienta = 0.85, minijuego_web = 1.30 },
  red_social      = { portal = 1.15, foro = 1.35, tienda = 0.90, herramienta = 1.05, minijuego_web = 1.20 },
  buscador_web    = { portal = 1.34, foro = 0.95, tienda = 1.05, herramienta = 1.32, minijuego_web = 0.80 },
  musica_digital  = { portal = 1.18, foro = 1.15, tienda = 1.25, herramienta = 1.05, minijuego_web = 1.10 },
  banca_online    = { portal = 1.00, foro = 0.75, tienda = 1.22, herramienta = 1.35, minijuego_web = 0.65 },
  ciberseguridad  = { portal = 1.15, foro = 1.15, tienda = 1.10, herramienta = 1.34, minijuego_web = 0.70 },
  streaming_video = { portal = 1.28, foro = 1.10, tienda = 1.15, herramienta = 0.95, minijuego_web = 1.25 }
}

-- Tecnologías investigables para equipar en Motores de Juegos y Stacks Web
M.TECHNOLOGIES = {
  -- Rama Videojuegos
  {
    id = "tech_scroll_parallax",
    name = "Scroll Parallax Suave",
    branch = "game",
    era_year = 1984,
    research_cost = 320,
    research_weeks = 2,
    quality_bonus = 0.35,
    size_kb = 18,
    ram_kb = 12,
    cpu_cost = 4,
    gpu_cost = 6,
    opt_bonus = 0.0,
    desc = "Capas de fondo fluidas; mejora la presentación visual con bajo impacto."
  },
  {
    id = "tech_rle_compress",
    name = "Compresión RLE de Sprites",
    branch = "game",
    era_year = 1984,
    research_cost = 380,
    research_weeks = 2,
    quality_bonus = 0.20,
    size_kb = -25,
    ram_kb = -14,
    cpu_cost = 3,
    gpu_cost = 0,
    opt_bonus = 0.16,
    desc = "Reduce drásticamente el peso en disco y RAM del juego."
  },
  {
    id = "tech_fm_audio",
    name = "Síntesis FM Multicanal",
    branch = "game",
    era_year = 1986,
    research_cost = 520,
    research_weeks = 2,
    quality_bonus = 0.45,
    size_kb = 85,
    ram_kb = 48,
    cpu_cost = 8,
    gpu_cost = 2,
    opt_bonus = 0.0,
    desc = "Música y efectos instrumentales ricos para placas de sonido."
  },
  {
    id = "tech_dialog_tree",
    name = "Motor de Diálogos y Eventos",
    branch = "game",
    era_year = 1987,
    research_cost = 560,
    research_weeks = 2,
    quality_bonus = 0.45,
    size_kb = 110,
    ram_kb = 64,
    cpu_cost = 6,
    gpu_cost = 2,
    opt_bonus = 0.0,
    desc = "Guiones ramificados ideales para Aventuras y RPGs."
  },
  {
    id = "tech_lzw_pack",
    name = "Empaquetador LZW Avanzado",
    branch = "game",
    era_year = 1990,
    research_cost = 780,
    research_weeks = 3,
    quality_bonus = 0.28,
    size_kb = -420,
    ram_kb = -280,
    cpu_cost = 10,
    gpu_cost = 0,
    opt_bonus = 0.24,
    desc = "Gran mejora de optimización: comprime recursos pesados sin perder calidad."
  },
  {
    id = "tech_raycast_25d",
    name = "Renderizado 2.5D / Raycasting",
    branch = "game",
    era_year = 1992,
    research_cost = 1100,
    research_weeks = 3,
    quality_bonus = 0.65,
    size_kb = 950,
    ram_kb = 850,
    cpu_cost = 42,
    gpu_cost = 28,
    opt_bonus = 0.0,
    desc = "Perspectiva en primera persona rápida; exige buen procesador."
  },
  {
    id = "tech_cd_audio",
    name = "Cinemáticas y Audio CD",
    branch = "game",
    era_year = 1994,
    research_cost = 1350,
    research_weeks = 3,
    quality_bonus = 0.72,
    size_kb = 48000,
    ram_kb = 1400,
    cpu_cost = 28,
    gpu_cost = 24,
    opt_bonus = 0.0,
    desc = "Alta inmersión audiovisual, pero aumenta muchísimo el peso del juego."
  },
  {
    id = "tech_dyn_light",
    name = "Iluminación Dinámica 3D",
    branch = "game",
    era_year = 1997,
    research_cost = 1850,
    research_weeks = 4,
    quality_bonus = 0.85,
    size_kb = 6400,
    ram_kb = 6200,
    cpu_cost = 90,
    gpu_cost = 120,
    opt_bonus = 0.0,
    desc = "Sombras y luces en tiempo real; requiere GPU aceleradora 3D."
  },
  {
    id = "tech_physics_2d",
    name = "Física de Cuerpos y Colisiones",
    branch = "game",
    era_year = 1999,
    research_cost = 1600,
    research_weeks = 3,
    quality_bonus = 0.75,
    size_kb = 2200,
    ram_kb = 3200,
    cpu_cost = 65,
    gpu_cost = 15,
    opt_bonus = 0.04,
    desc = "Simulación física realista para plataformas, carreras y puzles."
  },
  -- Rama Web
  {
    id = "wtech_static_cache",
    name = "Caché de Páginas Estáticas",
    branch = "web",
    era_year = 1984,
    research_cost = 320,
    research_weeks = 2,
    quality_bonus = 0.35,
    size_kb = 0,
    ram_kb = 0,
    cpu_cost = 0,
    gpu_cost = 0,
    opt_bonus = 0.16,
    desc = "Acelera la respuesta y reduce carga en servidores pequeños."
  },
  {
    id = "wtech_gzip_stream",
    name = "Compresión GZIP de Red",
    branch = "web",
    era_year = 1988,
    research_cost = 520,
    research_weeks = 2,
    quality_bonus = 0.42,
    size_kb = 0,
    ram_kb = 0,
    cpu_cost = 0,
    gpu_cost = 0,
    opt_bonus = 0.22,
    desc = "Disminuye el ancho de banda y evita saturación con tráfico alto."
  },
  {
    id = "wtech_sessions_auth",
    name = "Sesiones y Cifrado de Cuentas",
    branch = "web",
    era_year = 1990,
    research_cost = 650,
    research_weeks = 2,
    quality_bonus = 0.55,
    size_kb = 0,
    ram_kb = 0,
    cpu_cost = 0,
    gpu_cost = 0,
    opt_bonus = 0.05,
    desc = "Aumenta seguridad y confianza en tiendas, bancos y foros."
  },
  {
    id = "wtech_sql_index",
    name = "Índices SQL y Pool de Datos",
    branch = "web",
    era_year = 1993,
    research_cost = 900,
    research_weeks = 3,
    quality_bonus = 0.65,
    size_kb = 0,
    ram_kb = 0,
    cpu_cost = 0,
    gpu_cost = 0,
    opt_bonus = 0.14,
    desc = "Multiplica la velocidad de consultas y retención de usuarios."
  },
  {
    id = "wtech_css_layout",
    name = "Plantillas CSS Adaptativas",
    branch = "web",
    era_year = 1996,
    research_cost = 1050,
    research_weeks = 3,
    quality_bonus = 0.70,
    size_kb = 0,
    ram_kb = 0,
    cpu_cost = 0,
    gpu_cost = 0,
    opt_bonus = 0.06,
    desc = "Mejora notable en UX y diseño visual de portales y tiendas."
  },
  {
    id = "wtech_ajax_json",
    name = "Peticiones Asíncronas JSON",
    branch = "web",
    era_year = 2002,
    research_cost = 1550,
    research_weeks = 3,
    quality_bonus = 0.82,
    size_kb = 0,
    ram_kb = 0,
    cpu_cost = 0,
    gpu_cost = 0,
    opt_bonus = 0.12,
    desc = "Interfaz web fluida sin recargas completas de página."
  }
}

M.WEB_LOGOS = {
  { id = "weblogo_globe", name = "Globo de Red" },
  { id = "weblogo_forum", name = "Burbuja Comunidad" },
  { id = "weblogo_shop", name = "Bolsa Comercio" },
  { id = "weblogo_tool", name = "Terminal Herramienta" },
  { id = "weblogo_arcade", name = "Mando Juego Web" },
  { id = "weblogo_news", name = "Boletín Noticias" },
  { id = "weblogo_cloud", name = "Nube y Datos" },
  { id = "weblogo_stream", name = "Reproductor Media" }
}

-- Empresas competidoras con nombres 100% inventados y logos Pixel Art propios
M.COMPETITORS = {
  {
    id = "bitforge",
    name = "ForjaBit Interactiva",
    logo_id = "comp_bitforge",
    specialty = "game",
    founded_year = 1984,
    launch_interval_weeks = 10,
    starting_capital = 6800,
    skill_level = 6.2,
    preferred_topics = { "fantasia", "espacio", "estrategia" },
    desc = "Estudio veterano enfocado en aventuras y estrategia técnica."
  },
  {
    id = "starline",
    name = "Estrella Azul Soft",
    logo_id = "comp_starline",
    specialty = "game",
    founded_year = 1984,
    launch_interval_weeks = 11,
    starting_capital = 5200,
    skill_level = 5.9,
    preferred_topics = { "piratas", "carreras", "plataformas" },
    desc = "Especialistas en arcades coloridos y juegos familiares."
  },
  {
    id = "nexored",
    name = "Nexo Redes & Datos",
    logo_id = "comp_nexored",
    specialty = "web",
    founded_year = 1984,
    launch_interval_weeks = 12,
    starting_capital = 6100,
    skill_level = 6.1,
    preferred_topics = { "tecnologia", "noticias", "finanzas" },
    desc = "Pioneros en portales informativos y directorios en red."
  },
  {
    id = "solnaciente",
    name = "SolNaciente Arcade",
    logo_id = "comp_solnaciente",
    specialty = "game",
    founded_year = 1986,
    launch_interval_weeks = 9,
    starting_capital = 11500,
    skill_level = 7.1,
    preferred_topics = { "artes_marciales", "ciberpunk", "arcade" },
    desc = "Productora ágil famosa por sus éxitos de acción y reflejos."
  },
  {
    id = "hiperred",
    name = "HiperRed Comunicaciones",
    logo_id = "comp_hiperred",
    specialty = "web",
    founded_year = 1989,
    launch_interval_weeks = 10,
    starting_capital = 14000,
    skill_level = 6.9,
    preferred_topics = { "comercio", "videojuegos", "red_social" },
    desc = "Operadora agresiva de foros masivos y tiendas digitales."
  },
  {
    id = "vertice",
    name = "Vértice Digital",
    logo_id = "comp_vertice",
    specialty = "game",
    founded_year = 1992,
    launch_interval_weeks = 8,
    starting_capital = 24000,
    skill_level = 7.8,
    preferred_topics = { "ciberpunk", "survival_horror", "espacio" },
    desc = "Referente tecnológico en motores 2.5D y gráficos 3D tempranos."
  },
  {
    id = "buho",
    name = "Búho Web Systems",
    logo_id = "comp_buho",
    specialty = "web",
    founded_year = 1995,
    launch_interval_weeks = 9,
    starting_capital = 28000,
    skill_level = 7.6,
    preferred_topics = { "buscador_web", "educacion", "banca_online" },
    desc = "Firma especializada en buscadores, banca y herramientas escalables."
  }
}

M.SERVER_TIERS = {
  { id = "garage_local", name = "Servidor Casero (Garaje)", monthly_cost = 0, capacity = 180, db_bonus = 0.0, reliability = 0.78, note = "Sin costo mensual, pero capacidad muy limitada." },
  { id = "dedicated_basic", name = "Servidor Dedicado Básico", monthly_cost = 120, capacity = 1600, db_bonus = 0.6, reliability = 0.90, note = "Buena estabilidad para portales y foros crecientes." },
  { id = "dedicated_sql", name = "Servidor + Base de Datos SQL", monthly_cost = 240, capacity = 6500, db_bonus = 1.3, reliability = 0.98, note = "Alta capacidad transaccional, ideal para tiendas y herramientas." },
  { id = "cluster_cloud", name = "Clúster Balanceado + Réplica DB", monthly_cost = 520, capacity = 24000, db_bonus = 1.8, reliability = 0.995, note = "Soporta portales masivos, buscadores y streaming." }
}

M.LOADING_TIPS = {
  "En 1984, la CommoBox 64 domina los hogares con 64 KB de RAM: optimiza bien tus juegos.",
  "Los usuarios promedio suelen tener la RAM común, no la máxima de la plataforma.",
  "Equipa tecnologías investigadas dentro de tu motor para mejorar calidad o reducir peso.",
  "Los competidores lanzan juegos y webs según su especialidad; observa su capital estimado.",
  "Cada proyecto terminado sube poco a poco tus 7 atributos hasta el límite de 50."
}

function get_catalog()
  return M
end

return M
