-- Reglas de simulación y críticas estructuradas en Lua 5.5.1 para "Programmer's Hard Times".
-- Propósito: Calcular de forma determinista y transparente las notas de críticos (1 a 10 estrellas),
-- ventas de videojuegos, tráfico de servicios web y valor de venta sin aleatoriedad arbitraria.

local function clamp(val, min_v, max_v)
  if val < min_v then return min_v end
  if val > max_v then return max_v end
  return val
end

local function round_half(val)
  return math.floor(val * 2.0 + 0.5) / 2.0
end

local function find_by_id(list, id)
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
  -- diff = 0 -> 1.0 (perfecto); diff >= 24 -> ~0.35
  return clamp(1.0 - (diff / 34.0), 0.35, 1.0)
end

-- Evalúa un videojuego terminado usando estadísticas del programador, compatibilidad,
-- puntos invertidos por fase y bugs restantes.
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

  local stats = input.stats or {}
  local stat_design = tonumber(stats.design or 5)
  local stat_prog = tonumber(stats.programming or 5)
  local stat_sys = tonumber(stats.systems or 5)
  local stat_prod = tonumber(stats.product or 5)
  local stat_research = tonumber(stats.research or 5)

  -- Factor de experiencia (escala de 3..50 -> aporte realista desde 1984)
  local design_skill = clamp(4.2 + (stat_design * 0.11) + (stat_research * 0.04), 4.0, 10.0)
  local tech_skill = clamp((4.2 + (stat_prog * 0.10) + (stat_sys * 0.06)) * (fw.tech_bonus or 1.0), 4.0, 10.0)
  local art_sound_skill = clamp(3.8 + (stat_prod * 0.11) + (stat_design * 0.05), 3.5, 10.0)
  local polish_skill = clamp(4.0 + (stat_sys * 0.08) + (stat_prog * 0.06), 4.0, 10.0)

  -- Cada área real depende de cuántos puntos asignó el jugador vs lo ideal del género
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

  -- 4 críticos con criterios diferenciados y explicaciones concretas
  local score_bit64 = clamp(round_half(((raw_tech * 0.42 + raw_polish * 0.33 + raw_design * 0.25) * (0.75 + 0.25 * align) * (0.85 + 0.15 * synergy)) - bug_penalty * 0.9), 1.0, 10.0)
  local score_pixel = clamp(round_half(((raw_design * 0.42 + raw_sound * 0.38 + raw_tech * 0.20) * (0.72 + 0.28 * align) * (0.80 + 0.20 * synergy)) - bug_penalty * 0.7), 1.0, 10.0)
  local score_radar = clamp(round_half(((raw_design * 0.35 + raw_sound * 0.25 + raw_tech * 0.20 + raw_polish * 0.20) * (0.68 + 0.32 * synergy) * (0.80 + 0.20 * align)) - bug_penalty * 0.8), 1.0, 10.0)
  local score_guia  = clamp(round_half(((raw_polish * 0.40 + raw_design * 0.30 + raw_tech * 0.30) * (0.78 + 0.22 * align)) - bug_penalty * 1.15), 1.0, 10.0)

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
    if align >= 0.85 then return "Enfoque de desarrollo muy acertado para " .. genre.name .. "."
    else return "La distribución de esfuerzo no aprovecha lo que pide un " .. genre.name .. "." end
  end

  local critics = {
    {
      name = "Revista Bit-64",
      focus = "Técnica y Motor",
      stars = score_bit64,
      comment = slider_msg() .. " " .. (t_ratio >= 0.9 and "Buen aprovechamiento técnico en " .. platform.name .. "." or "Faltó mayor inversión en programación/motor.")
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
      focus = "Pulido y Estabilidad",
      stars = score_guia,
      comment = bug_msg()
    }
  }

  local demand_mult = math.max(0.15, (avg / 6.2) ^ 1.75)
  local base_units = 220 * platform.market_share * synergy * demand_mult
  local units_sold = math.max(15, math.floor(base_units + 0.5))
  local gross_revenue = units_sold * platform.price_per_unit
  local net_profit = gross_revenue - (platform.license_cost or 0) - (fw.cost or 0)

  return {
    average_stars = avg,
    synergy = synergy,
    alignment = align,
    critics = critics,
    units_sold = units_sold,
    gross_revenue = gross_revenue,
    net_profit = net_profit
  }
end

-- Evalúa un servicio o página web creada por el jugador.
-- Calcula nota de 1 a 10 estrellas, usuarios activos iniciales, ingresos mensuales y precio de venta.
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

  local stats = input.stats or {}
  local stat_design = tonumber(stats.design or 5)
  local stat_prog = tonumber(stats.programming or 5)
  local stat_sys = tonumber(stats.systems or 5)
  local stat_prod = tonumber(stats.product or 5)

  local arch_q = clamp((4.0 + stat_sys * 0.11 + stat_prog * 0.06) * (0.6 + 0.4 * ((input.slider_backend or 1) / math.max(1, wcat.ideal.backend))), 3.5, 10.0)
  local ux_q   = clamp((4.0 + stat_design * 0.11 + stat_prod * 0.06) * (0.6 + 0.4 * ((input.slider_ux or 1) / math.max(1, wcat.ideal.ux))), 3.5, 10.0)
  local sec_q  = clamp((3.8 + stat_sys * 0.09 + (server.db_bonus or 0)) * (0.6 + 0.4 * ((input.slider_security or 1) / math.max(1, wcat.ideal.security))), 3.5, 10.0)
  local perf_q = clamp((4.0 + stat_prog * 0.09 + stat_sys * 0.05) * (stack.perf_bonus or 1.0) * (0.6 + 0.4 * ((input.slider_perf or 1) / math.max(1, wcat.ideal.perf))), 3.5, 10.0)

  local bugs = tonumber(input.unfixed_bugs or 0)
  local bug_penalty = math.min(4.0, bugs * 0.5)

  -- Demanda potencial vs capacidad del servidor elegido
  local quality_raw = ((arch_q * 0.27 + ux_q * 0.28 + sec_q * 0.22 + perf_q * 0.23) * (0.72 + 0.28 * align) * (0.80 + 0.20 * synergy)) - bug_penalty
  local potential_users = math.max(40, math.floor(140 * (math.max(1.0, quality_raw) / 5.0) ^ 2.0 * synergy))
  local active_users = math.min(potential_users, server.capacity)
  local overload_penalty = 0.0
  if potential_users > server.capacity then
    overload_penalty = clamp((potential_users - server.capacity) / potential_users * 2.2, 0.2, 2.2)
  end

  local final_stars = clamp(round_half(quality_raw - overload_penalty), 1.0, 10.0)
  local monthly_revenue = math.floor(active_users * (0.28 + 0.04 * final_stars) * synergy)
  local monthly_net = monthly_revenue - server.monthly_cost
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
      comment = (potential_users > server.capacity and "El servidor actual se saturó por exceso de tráfico (" .. tostring(potential_users) .. " visitas frente a " .. tostring(server.capacity) .. " de límite)." or "Carga fluida dentro de la capacidad del servidor.")
    },
    {
      name = "Valoración Comercial",
      focus = "Mercado y Estabilidad",
      stars = final_stars,
      comment = (bugs == 0 and "Servicio estable sin errores críticos." or "Quedaron " .. tostring(bugs) .. " bugs afectando la retención.")
    }
  }

  return {
    average_stars = final_stars,
    synergy = synergy,
    alignment = align,
    critics = critics,
    potential_users = potential_users,
    active_users = active_users,
    server_capacity = server.capacity,
    monthly_revenue = monthly_revenue,
    monthly_cost = server.monthly_cost,
    monthly_net = monthly_net,
    buyout_price = buyout_price
  }
end
