-- Reglas de simulación, peso/optimización, progresión lenta de atributos y competidores en Lua 5.5.1.
-- Propósito: Evaluar videojuegos y servicios web con críticas 1-10 estrellas, calcular el peso
-- y consumo de RAM/CPU/GPU frente al equipo común de usuarios, otorgar experiencia gradual
-- a los 7 atributos (máx. 50) y simular lanzamientos y capital estimado de empresas rivales.

local function clamp(val, min_v, max_v)
  if val < min_v then return min_v end
  if val > max_v then return max_v end
  return val
end

local function round_half(val)
  return math.floor(val * 2.0 + 0.5) / 2.0
end

local function find_by_id(list, id)
  if not list then return nil end
  for _, item in ipairs(list) do
    if item.id == id then
      return item
    end
  end
  return nil
end

local function slider_alignment(actual, ideal)
  local diff =
    math.abs((actual.a or 0) - (ideal.a or 0)) +
    math.abs((actual.b or 0) - (ideal.b or 0)) +
    math.abs((actual.c or 0) - (ideal.c or 0)) +
    math.abs((actual.d or 0) - (ideal.d or 0))
  return clamp(1.0 - (diff / 34.0), 0.35, 1.0)
end

-- Calcula el peso estimado, RAM requerida, carga CPU/GPU y optimización de un juego.
function estimate_game_footprint(input)
  local cat = get_catalog()
  local fw = find_by_id(cat.GAME_FRAMEWORKS, input.framework_id) or cat.GAME_FRAMEWORKS[1]
  local platform = find_by_id(cat.PLATFORMS, input.platform_id) or cat.PLATFORMS[1]
  local stats = input.stats or {}
  local stat_sys = tonumber(stats.systems or 5)
  local stat_prog = tonumber(stats.programming or 5)

  local slider_tech = tonumber(input.slider_tech or 6)
  local slider_sound_art = tonumber(input.slider_sound_art or 6)
  local slider_polish = tonumber(input.slider_polish or 6)

  local equipped = input.equipped_techs or {}
  local tech_quality_bonus = 0.0
  local extra_size_kb = 0.0
  local extra_ram_kb = 0.0
  local extra_cpu = 0.0
  local extra_gpu = 0.0
  local tech_opt_bonus = 0.0

  for _, tid in ipairs(equipped) do
    local t = find_by_id(cat.TECHNOLOGIES, tid)
    if t and t.branch == "game" then
      tech_quality_bonus = tech_quality_bonus + (t.quality_bonus or 0)
      extra_size_kb = extra_size_kb + (t.size_kb or 0)
      extra_ram_kb = extra_ram_kb + (t.ram_kb or 0)
      extra_cpu = extra_cpu + (t.cpu_cost or 0)
      extra_gpu = extra_gpu + (t.gpu_cost or 0)
      tech_opt_bonus = tech_opt_bonus + (t.opt_bonus or 0)
    end
  end

  -- Optimización natural por atributos (Sistemas + Programación), slider de Pulido y techs de compresión
  local base_opt = 0.14 + (stat_sys * 0.0065) + (stat_prog * 0.0045) + (slider_polish * 0.022) + tech_opt_bonus
  local opt_factor = clamp(base_opt, 0.12, 0.68)
  local optimization_pct = math.floor(clamp(opt_factor * 135.0, 15, 99) + 0.5)

  -- Tamaño bruto según motor + ambición audiovisual/técnica + tecnologías
  local raw_size = (fw.base_size_kb or 48) * (0.75 + slider_sound_art * 0.06 + slider_tech * 0.03) + extra_size_kb
  raw_size = math.max(18.0, raw_size)
  local final_size_kb = math.max(14, math.floor(raw_size * (1.0 - opt_factor * 0.62) + 0.5))

  local raw_ram = (fw.base_ram_kb or 32) * (0.78 + slider_tech * 0.04 + slider_sound_art * 0.03) + extra_ram_kb
  raw_ram = math.max(16.0, raw_ram)
  local final_ram_kb = math.max(16, math.floor(raw_ram * (1.0 - opt_factor * 0.52) + 0.5))

  local cpu_load = math.max(4, math.floor(((fw.base_cpu or 10) + slider_tech * 1.4 + extra_cpu) * (1.0 - opt_factor * 0.28) + 0.5))
  local gpu_load = math.max(3, math.floor(((fw.base_gpu or 8) + slider_sound_art * 1.3 + extra_gpu) * (1.0 - opt_factor * 0.25) + 0.5))

  local ram_common = tonumber(platform.ram_common_kb or 64)
  local ram_max = tonumber(platform.ram_max_kb or 64)
  local sto_common = tonumber(platform.storage_common_kb or 170)
  local sto_max = tonumber(platform.storage_max_kb or 340)
  local cpu_max = tonumber(platform.cpu_max_power or 28)
  local gpu_max = tonumber(platform.gpu_max_power or 22)

  local fits_common_ram = final_ram_kb <= ram_common
  local fits_max_ram = final_ram_kb <= ram_max
  local fits_common_storage = final_size_kb <= sto_common
  local fits_max_storage = final_size_kb <= sto_max
  local fits_cpu = cpu_load <= cpu_max
  local fits_gpu = gpu_load <= gpu_max

  -- Alcance sobre la mayoría de usuarios (los que tienen RAM y almacenamiento común)
  local reach = 1.0
  local hw_penalty = 0.0
  local notes = {}

  if not fits_max_ram then
    reach = reach * 0.35
    hw_penalty = hw_penalty + 2.1
    table.insert(notes, "Supera la RAM máxima de la plataforma")
  elseif not fits_common_ram then
    reach = reach * 0.62
    hw_penalty = hw_penalty + 0.85
    table.insert(notes, "Excede la RAM común de la mayoría de usuarios")
  end

  if not fits_max_storage then
    reach = reach * 0.38
    hw_penalty = hw_penalty + 1.8
    table.insert(notes, "El peso excede el almacenamiento máximo")
  elseif not fits_common_storage then
    reach = reach * 0.70
    hw_penalty = hw_penalty + 0.65
    table.insert(notes, "Peso elevado frente al almacenamiento común")
  end

  if not fits_cpu then
    reach = reach * 0.68
    hw_penalty = hw_penalty + 1.1
    table.insert(notes, "Exige más CPU de la soportada")
  end
  if not fits_gpu then
    reach = reach * 0.72
    hw_penalty = hw_penalty + 0.9
    table.insert(notes, "Sobrepasa la capacidad gráfica/GPU")
  end

  if #notes == 0 then
    table.insert(notes, "Corre fluido en el equipo común de la mayoría de usuarios")
  end

  return {
    size_kb = final_size_kb,
    ram_kb = final_ram_kb,
    cpu_load = cpu_load,
    gpu_load = gpu_load,
    optimization_pct = optimization_pct,
    tech_quality_bonus = tech_quality_bonus,
    fits_common_ram = fits_common_ram,
    fits_max_ram = fits_max_ram,
    fits_common_storage = fits_common_storage,
    fits_max_storage = fits_max_storage,
    fits_cpu = fits_cpu,
    fits_gpu = fits_gpu,
    market_reach_mult = clamp(reach, 0.18, 1.08),
    hw_penalty = hw_penalty,
    fit_summary = table.concat(notes, " · ")
  }
end

-- Evalúa un videojuego terminado usando estadísticas, optimización/peso, tecnologías y bugs.
function evaluate_game(input)
  local cat = get_catalog()
  local genre = find_by_id(cat.GAME_GENRES, input.genre_id) or cat.GAME_GENRES[1]
  local platform = find_by_id(cat.PLATFORMS, input.platform_id) or cat.PLATFORMS[1]
  local fw = find_by_id(cat.GAME_FRAMEWORKS, input.framework_id) or cat.GAME_FRAMEWORKS[1]

  local synergy = 1.0
  local topic_map = cat.TOPIC_GENRE_SYNERGY[input.topic_id]
  if topic_map and topic_map[genre.id] then
    synergy = topic_map[genre.id]
  end

  local align = slider_alignment(
    { a = input.slider_design, b = input.slider_tech, c = input.slider_sound_art, d = input.slider_polish },
    { a = genre.ideal.design, b = genre.ideal.tech, c = genre.ideal.sound_art, d = genre.ideal.polish }
  )

  local footprint = estimate_game_footprint(input)

  local stats = input.stats or {}
  local stat_design = tonumber(stats.design or 5)
  local stat_prog = tonumber(stats.programming or 5)
  local stat_sys = tonumber(stats.systems or 5)
  local stat_prod = tonumber(stats.product or 5)
  local stat_research = tonumber(stats.research or 5)

  local tech_bonus_pts = footprint.tech_quality_bonus or 0.0

  local design_skill = clamp(4.2 + (stat_design * 0.11) + (stat_research * 0.04), 4.0, 10.0)
  local tech_skill = clamp((4.2 + (stat_prog * 0.10) + (stat_sys * 0.06)) * (fw.tech_bonus or 1.0) + tech_bonus_pts * 0.45, 4.0, 10.0)
  local art_sound_skill = clamp(3.8 + (stat_prod * 0.11) + (stat_design * 0.05) + tech_bonus_pts * 0.35, 3.5, 10.0)
  local polish_skill = clamp(4.0 + (stat_sys * 0.08) + (stat_prog * 0.06) + ((footprint.optimization_pct - 50) * 0.015), 4.0, 10.0)

  local d_ratio = clamp((input.slider_design or 1) / math.max(1, genre.ideal.design), 0.45, 1.2)
  local t_ratio = clamp((input.slider_tech or 1) / math.max(1, genre.ideal.tech), 0.45, 1.2)
  local s_ratio = clamp((input.slider_sound_art or 1) / math.max(1, genre.ideal.sound_art), 0.45, 1.2)
  local p_ratio = clamp((input.slider_polish or 1) / math.max(1, genre.ideal.polish), 0.45, 1.2)

  local raw_design = design_skill * (0.55 + 0.45 * d_ratio)
  local raw_tech = tech_skill * (0.55 + 0.45 * t_ratio)
  local raw_sound = art_sound_skill * (0.55 + 0.45 * s_ratio)
  local raw_polish = polish_skill * (0.55 + 0.45 * p_ratio)

  local bugs = tonumber(input.unfixed_bugs or 0)
  local bug_penalty = math.min(4.0, bugs * 0.48)
  local hw_pen = footprint.hw_penalty or 0.0

  local score_bit64 = clamp(round_half(((raw_tech * 0.42 + raw_polish * 0.33 + raw_design * 0.25) * (0.75 + 0.25 * align) * (0.85 + 0.15 * synergy)) - bug_penalty * 0.9 - hw_pen * 0.7), 1.0, 10.0)
  local score_pixel = clamp(round_half(((raw_design * 0.42 + raw_sound * 0.38 + raw_tech * 0.20) * (0.72 + 0.28 * align) * (0.80 + 0.20 * synergy)) - bug_penalty * 0.7 - hw_pen * 0.3), 1.0, 10.0)
  local score_radar = clamp(round_half(((raw_design * 0.35 + raw_sound * 0.25 + raw_tech * 0.20 + raw_polish * 0.20) * (0.68 + 0.32 * synergy) * (0.80 + 0.20 * align)) - bug_penalty * 0.8 - hw_pen * 0.35), 1.0, 10.0)
  local score_guia  = clamp(round_half(((raw_polish * 0.40 + raw_design * 0.30 + raw_tech * 0.30) * (0.78 + 0.22 * align)) - bug_penalty * 1.15 - hw_pen * 0.9), 1.0, 10.0)

  local avg = round_half((score_bit64 + score_pixel + score_radar + score_guia) / 4.0)

  local function combo_msg()
    if synergy >= 1.2 then return "La mezcla de tema y género encaja de maravilla."
    elseif synergy <= 0.85 then return "El tema elegido no termina de encajar con este género."
    else return "Combinación clásica y funcional de género y tema." end
  end

  local function bug_msg()
    if bugs == 0 then return "Ejecución limpia sin errores visibles."
    elseif bugs <= 2 then return "Algunos fallos menores en momentos puntuales."
    else return "Demasiados bugs sin corregir arruinan la experiencia." end
  end

  local function slider_msg()
    if align >= 0.85 then return "Enfoque muy acertado para " .. genre.name .. "."
    else return "La distribución de esfuerzo no aprovecha lo que pide un " .. genre.name .. "." end
  end

  local critics = {
    {
      name = "Revista Bit-64",
      focus = "Técnica, Motor y Peso",
      stars = score_bit64,
      comment = slider_msg() .. " " .. footprint.fit_summary .. "."
    },
    {
      name = "Crónica Pixel",
      focus = "Diseño y Sonido",
      stars = score_pixel,
      comment = (d_ratio >= 0.9 and "Jugabilidad sólida." or "El diseño base se siente corto.") .. " " .. (s_ratio >= 0.85 and "Apartado visual y sonoro agradable." or "El sonido y arte quedaron descuidados.")
    },
    {
      name = "Radar Lúdico",
      focus = "Tema y Propuesta",
      stars = score_radar,
      comment = combo_msg()
    },
    {
      name = "Guía del Jugador",
      focus = "Pulido y Optimización",
      stars = score_guia,
      comment = bug_msg() .. " Optimización: " .. tostring(footprint.optimization_pct) .. "%."
    }
  }

  local demand_mult = math.max(0.15, (avg / 6.2) ^ 1.75)
  local base_units = 240 * platform.market_share * synergy * demand_mult * (footprint.market_reach_mult or 1.0)
  local units_sold = math.max(15, math.floor(base_units + 0.5))
  local gross_revenue = units_sold * platform.price_per_unit
  local net_profit = gross_revenue - (platform.license_cost or 0) - (fw.cost or 0)

  -- Experiencia lenta y bien balanceada hacia los 7 atributos (0.15..0.55 por proyecto)
  local q_mult = 0.70 + (avg / 10.0) * 0.55
  local fixed_bugs = tonumber(input.fixed_bugs or 0)
  local stat_xp_gains = {
    design = round_half((0.12 + (input.slider_design or 6) * 0.032) * q_mult * 10.0) / 10.0,
    programming = round_half((0.14 + (input.slider_tech or 6) * 0.035) * q_mult * 10.0) / 10.0,
    speed = round_half((0.16 + ((fw.speed_bonus or 1.0) - 0.8) * 0.25) * q_mult * 10.0) / 10.0,
    research = round_half((0.10 + (synergy - 0.7) * 0.25) * q_mult * 10.0) / 10.0,
    bugfix = round_half((0.10 + math.min(0.45, fixed_bugs * 0.06)) * 10.0) / 10.0,
    systems = round_half((0.12 + (input.slider_polish or 6) * 0.025 + (footprint.optimization_pct / 250.0)) * q_mult * 10.0) / 10.0,
    product = round_half((0.12 + (input.slider_sound_art or 6) * 0.030) * q_mult * 10.0) / 10.0
  }

  return {
    average_stars = avg,
    synergy = synergy,
    alignment = align,
    critics = critics,
    units_sold = units_sold,
    gross_revenue = gross_revenue,
    net_profit = net_profit,
    footprint = footprint,
    stat_xp_gains = stat_xp_gains
  }
end

-- Evalúa un servicio o página web creada por el jugador (incluyendo techs equipadas y XP gradual).
function evaluate_web(input)
  local cat = get_catalog()
  local wcat = find_by_id(cat.WEB_CATEGORIES, input.category_id) or cat.WEB_CATEGORIES[1]
  local server = find_by_id(cat.SERVER_TIERS, input.server_id) or cat.SERVER_TIERS[1]
  local stack = find_by_id(cat.WEB_STACKS, input.stack_id) or cat.WEB_STACKS[1]

  local synergy = 1.0
  local tmap = cat.WEB_SYNERGY[input.topic_id]
  if tmap and tmap[wcat.id] then
    synergy = tmap[wcat.id]
  end

  local align = slider_alignment(
    { a = input.slider_backend, b = input.slider_ux, c = input.slider_security, d = input.slider_perf },
    { a = wcat.ideal.backend, b = wcat.ideal.ux, c = wcat.ideal.security, d = wcat.ideal.perf }
  )

  local equipped = input.equipped_techs or {}
  local tech_quality_bonus = 0.0
  local web_opt_bonus = 0.0
  for _, tid in ipairs(equipped) do
    local t = find_by_id(cat.TECHNOLOGIES, tid)
    if t and t.branch == "web" then
      tech_quality_bonus = tech_quality_bonus + (t.quality_bonus or 0)
      web_opt_bonus = web_opt_bonus + (t.opt_bonus or 0)
    end
  end

  local stats = input.stats or {}
  local stat_design = tonumber(stats.design or 5)
  local stat_prog = tonumber(stats.programming or 5)
  local stat_sys = tonumber(stats.systems or 5)
  local stat_prod = tonumber(stats.product or 5)
  local stat_research = tonumber(stats.research or 5)

  local arch_q = clamp((4.0 + stat_sys * 0.11 + stat_prog * 0.06 + tech_quality_bonus * 0.45) * (0.6 + 0.4 * ((input.slider_backend or 1) / math.max(1, wcat.ideal.backend))), 3.5, 10.0)
  local ux_q   = clamp((4.0 + stat_design * 0.11 + stat_prod * 0.06 + stat_research * 0.02 + tech_quality_bonus * 0.35) * (0.6 + 0.4 * ((input.slider_ux or 1) / math.max(1, wcat.ideal.ux))), 3.5, 10.0)
  local sec_q  = clamp((3.8 + stat_sys * 0.09 + (server.db_bonus or 0) + tech_quality_bonus * 0.30) * (0.6 + 0.4 * ((input.slider_security or 1) / math.max(1, wcat.ideal.security))), 3.5, 10.0)
  local perf_q = clamp((4.0 + stat_prog * 0.09 + stat_sys * 0.05) * (stack.perf_bonus or 1.0) * (1.0 + web_opt_bonus * 0.35) * (0.6 + 0.4 * ((input.slider_perf or 1) / math.max(1, wcat.ideal.perf))), 3.5, 10.0)

  local bugs = tonumber(input.unfixed_bugs or 0)
  local bug_penalty = math.min(4.0, bugs * 0.5)

  local effective_cap = math.floor(server.capacity * (1.0 + web_opt_bonus * 0.85))
  local quality_raw = ((arch_q * 0.27 + ux_q * 0.28 + sec_q * 0.22 + perf_q * 0.23) * (0.72 + 0.28 * align) * (0.80 + 0.20 * synergy)) - bug_penalty
  local potential_users = math.max(40, math.floor(140 * (math.max(1.0, quality_raw) / 5.0) ^ 2.0 * synergy))
  local active_users = math.min(potential_users, effective_cap)
  local overload_penalty = 0.0
  if potential_users > effective_cap then
    overload_penalty = clamp((potential_users - effective_cap) / potential_users * 2.2, 0.2, 2.2)
  end

  local final_stars = clamp(round_half(quality_raw - overload_penalty), 1.0, 10.0)
  local monthly_revenue = math.floor(active_users * (0.28 + 0.04 * final_stars) * synergy)
  local monthly_net = monthly_revenue - server.monthly_cost - (stack.cost or 0)
  local buyout_price = math.max(400, math.floor(monthly_revenue * 7.5 + final_stars * 180))

  local critics = {
    {
      name = "Auditoría Técnica",
      focus = "Backend y Base de Datos",
      stars = clamp(round_half((arch_q + sec_q) * 0.5 - bug_penalty * 0.8), 1.0, 10.0),
      comment = (server.db_bonus > 0.5 and "La base de datos responde con solidez." or "Un servidor con base de datos mejoraría seguridad y escala.")
    },
    {
      name = "Experiencia de Usuario",
      focus = "Interfaz y Rendimiento",
      stars = clamp(round_half((ux_q + perf_q) * 0.5 - overload_penalty), 1.0, 10.0),
      comment = (potential_users > effective_cap and "El servidor actual se saturó por exceso de tráfico (" .. tostring(potential_users) .. " visitas frente a " .. tostring(effective_cap) .. " efectivos)." or "Carga fluida dentro de la capacidad efectiva (" .. tostring(effective_cap) .. " usuarios).")
    },
    {
      name = "Valoración Comercial",
      focus = "Mercado y Estabilidad",
      stars = final_stars,
      comment = (bugs == 0 and "Servicio estable sin errores críticos." or "Quedaron " .. tostring(bugs) .. " bugs afectando la retención.")
    }
  }

  local q_mult = 0.70 + (final_stars / 10.0) * 0.55
  local fixed_bugs = tonumber(input.fixed_bugs or 0)
  local stat_xp_gains = {
    design = round_half((0.12 + (input.slider_ux or 6) * 0.030) * q_mult * 10.0) / 10.0,
    programming = round_half((0.14 + (input.slider_backend or 6) * 0.032) * q_mult * 10.0) / 10.0,
    speed = round_half((0.14 + (input.slider_perf or 6) * 0.025) * q_mult * 10.0) / 10.0,
    research = round_half((0.10 + (synergy - 0.7) * 0.25) * q_mult * 10.0) / 10.0,
    bugfix = round_half((0.10 + math.min(0.45, fixed_bugs * 0.06)) * 10.0) / 10.0,
    systems = round_half((0.15 + (input.slider_security or 6) * 0.030 + web_opt_bonus * 0.4) * q_mult * 10.0) / 10.0,
    product = round_half((0.12 + (input.slider_ux or 6) * 0.022) * q_mult * 10.0) / 10.0
  }

  return {
    average_stars = final_stars,
    synergy = synergy,
    alignment = align,
    critics = critics,
    potential_users = potential_users,
    active_users = active_users,
    server_capacity = effective_cap,
    monthly_revenue = monthly_revenue,
    monthly_cost = server.monthly_cost,
    monthly_net = monthly_net,
    buyout_price = buyout_price,
    stat_xp_gains = stat_xp_gains
  }
end

-- Simula N semanas en los competidores: lanza juegos o webs según su especialidad,
-- actualiza su capital real interno y genera un CAPITAL ESTIMADO impreciso (nunca el real exacto).
function simulate_competitors_step(input)
  local cat = get_catalog()
  local year = tonumber(input.year or 1984)
  local weeks_passed = tonumber(input.weeks_passed or 1)
  local states = input.competitors or {}

  local game_prefixes = { "Crónica", "Odisea", "Furia", "Nexo", "Estrella", "Código", "Sombra", "Turbo" }
  local web_prefixes = { "Red", "Portal", "Foro", "Enlace", "Índice", "Plaza", "Nube", "Pulso" }
  local web_logos = cat.WEB_LOGOS or { { id = "weblogo_globe" } }

  local updated = {}
  local new_releases = {}

  for idx, comp_def in ipairs(cat.COMPETITORS or {}) do
    local st = nil
    for _, s in ipairs(states) do
      if s.id == comp_def.id then
        st = s
        break
      end
    end
    if st == nil then
      st = {
        id = comp_def.id,
        name = comp_def.name,
        logo_id = comp_def.logo_id,
        specialty = comp_def.specialty,
        founded_year = comp_def.founded_year,
        real_capital = comp_def.starting_capital,
        weeks_since_launch = (idx * 2) % (comp_def.launch_interval_weeks or 10),
        releases_count = 0,
        last_release = nil
      }
    end

    local active = year >= (comp_def.founded_year or 1984)
    local real_cap = tonumber(st.real_capital or comp_def.starting_capital)
    local w_since = tonumber(st.weeks_since_launch or 0)
    local rel_count = tonumber(st.releases_count or 0)
    local last_rel = st.last_release

    if active then
      -- Ingreso pasivo base mensual aproximado por catálogo previo
      real_cap = real_cap + math.floor(weeks_passed * (45 + rel_count * 18))
      w_since = w_since + weeks_passed
      local interval = tonumber(comp_def.launch_interval_weeks or 10)
      if w_since >= interval then
        w_since = w_since - interval
        rel_count = rel_count + 1
        local topics = comp_def.preferred_topics or { "espacio" }
        local topic_id = topics[((rel_count - 1) % #topics) + 1]
        local seed = (idx * 31 + rel_count * 17 + year) % 100
        local stars = clamp(round_half((comp_def.skill_level or 6.0) + ((seed % 5) - 2) * 0.4 + math.min(1.4, (year - 1984) * 0.08)), 3.5, 9.5)

        if comp_def.specialty == "game" then
          local prefix = game_prefixes[((rel_count + idx) % #game_prefixes) + 1]
          local title = prefix .. " " .. tostring(year % 100) .. " #" .. tostring(rel_count)
          local gain = math.floor((stars ^ 1.7) * 75 + 320)
          real_cap = real_cap + gain
          last_rel = {
            title = title,
            mode = "game",
            topic = topic_id,
            stars = stars,
            year = year,
            logo_id = comp_def.logo_id
          }
        else
          local prefix = web_prefixes[((rel_count + idx) % #web_prefixes) + 1]
          local title = prefix .. " " .. comp_def.name:match("^(%S+)") .. " " .. tostring(rel_count)
          local wlogo = web_logos[((rel_count + idx) % #web_logos) + 1].id
          local gain = math.floor((stars ^ 1.65) * 68 + 260)
          real_cap = real_cap + gain
          last_rel = {
            title = title,
            mode = "web",
            topic = topic_id,
            stars = stars,
            year = year,
            logo_id = wlogo
          }
        end

        table.insert(new_releases, {
          company_id = comp_def.id,
          company_name = comp_def.name,
          company_logo_id = comp_def.logo_id,
          specialty = comp_def.specialty,
          release = last_rel
        })
      end
    end

    -- Cálculo del CAPITAL ESTIMADO (impreciso/redondeado a propósito para ocultar el capital real)
    local bias_seed = ((idx * 19 + rel_count * 13 + year * 7) % 29) - 14 -- -14% a +14%
    local fuzzy_factor = 1.0 + (bias_seed / 100.0)
    -- Nunca exacto al 100%: si bias_seed dio 0, aplicamos +7%
    if bias_seed == 0 then fuzzy_factor = 1.07 end
    local raw_est = real_cap * fuzzy_factor
    local est_rounded = math.max(500, math.floor((raw_est + 250) / 500) * 500)

    table.insert(updated, {
      id = comp_def.id,
      name = comp_def.name,
      logo_id = comp_def.logo_id,
      specialty = comp_def.specialty,
      founded_year = comp_def.founded_year,
      active = active,
      desc = comp_def.desc,
      real_capital = real_cap,
      estimated_capital = est_rounded,
      weeks_since_launch = w_since,
      releases_count = rel_count,
      last_release = last_rel
    })
  end

  return {
    competitors = updated,
    new_releases = new_releases
  }
end
