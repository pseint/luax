-- Calculadora CE 7.4+ — UI/UX moderna (Gen Z 2026)
-- Archivo: calculadora_ce_modern.lua
-- Instrucciones: abrir Cheat Engine 7.4+, Table -> Show Lua Engine -> pegar y ejecutar.
-- Características:
--  - Interfaz moderna con degradado y animaciones ligeras
--  - Operaciones básicas y funciones matemáticas (sin, cos, tan, sqrt, log, exp, etc.)
--  - Memoria y historial
--  - Evaluador seguro (sandbox) que evita ejecución arbitraria

-- -------------------------
-- Configuración de seguridad
-- -------------------------
local allowed_funcs = {
  sin=true, cos=true, tan=true, asin=true, acos=true, atan=true,
  sqrt=true, log=true, exp=true, abs=true, floor=true, ceil=true,
  deg=true, rad=true, pi=true
}

local function build_sandbox()
  local env = {}
  for k,v in pairs(math) do
    if allowed_funcs[k] then env[k] = v end
  end
  env.pi = math.pi
  env.deg = math.deg
  env.rad = math.rad
  env.abs = math.abs
  env.floor = math.floor
  env.ceil = math.ceil
  env.tonumber = tonumber
  env.tostring = tostring
  return env
end

local function validate_expression(expr)
  if not expr or expr == "" then return false, "Expresión vacía" end
  if expr:match("[%c%z]") then return false, "Caracteres de control no permitidos" end
  for id in expr:gmatch("([A-Za-z_][A-Za-z0-9_]*)") do
    if not allowed_funcs[id] then
      return false, "Función/identificador no permitido: " .. id
    end
  end
  if expr:match("[^%d%+%-%*/%%%^%.,%(%)%sA-Za-z_]") then
    return false, "Caracteres inválidos en la expresión"
  end
  return true
end

local function safe_eval(expr)
  local ok,msg = validate_expression(expr)
  if not ok then return false, msg end
  local env = build_sandbox()
  local src = "return " .. expr
  if load then
    local success, loader = pcall(load, src, "calc", "t", env)
    if success and loader then
      local status, res = pcall(loader)
      if status then return true, res end
      return false, "Error al evaluar: "..tostring(res)
    end
  end
  if loadstring then
    local chunk, err = loadstring(src)
    if not chunk then return false, "Error de sintaxis: "..tostring(err) end
    if setfenv then
      setfenv(chunk, env)
      local status, res = pcall(chunk)
      if status then return true, res end
      return false, "Error al evaluar: "..tostring(res)
    else
      return false, "Sandbox no soportado en esta versión de Lua"
    end
  end
  return false, "No se pudo evaluar la expresión en este entorno de Lua"
end

-- -------------------------
-- Utilidades de color / tween
-- -------------------------
local function clamp(v,a,b) if v<a then return a end if v>b then return b end return v end
local function lerp(a,b,t) return a + (b-a)*t end
local function hexToRgb(hex)
  hex = hex:gsub("#","")
  return tonumber("0x"..hex:sub(1,2)), tonumber("0x"..hex:sub(3,4)), tonumber("0x"..hex:sub(5,6))
end
local function rgbToColor(r,g,b) return (r<<16) + (g<<8) + b end -- VCL Color as integer
local function colorToRgb(c)
  local r = (c >> 16) & 0xFF
  local g = (c >> 8) & 0xFF
  local b = c & 0xFF
  return r,g,b
end

-- -------------------------
-- Creación del formulario
-- -------------------------
local form = createForm(false)
form.Caption = "Calc • CE Mod (Gen Z 2026)"
form.Width = 540
form.Height = 420
form.Position = "poScreenCenter"
form.BorderStyle = "bsSizeable"
form.Font.Size = 10
form.Font.Name = "Segoe UI"

local gradientPhase = 0
form.OnPaint = function(s, canvas)
  local w = form.ClientWidth
  local h = form.ClientHeight
  gradientPhase = (gradientPhase + 0.002) % 1.0
  local c1r,c1g,c1b = hexToRgb("#FF6BCE")
  local c2r,c2g,c2b = hexToRgb("#6BE7FF")
  for y=0,h-1 do
    local t = (y/h + gradientPhase) % 1
    local rr = math.floor(lerp(c1r, c2r, t))
    local gg = math.floor(lerp(c1g, c2g, t))
    local bb = math.floor(lerp(c1b, c2b, t))
    canvas.Pen.Color = rgbToColor(rr,gg,bb)
    canvas.MoveTo(0,y)
    canvas.LineTo(w,y)
  end
  canvas.Brush.Style = "bsClear"
  canvas.Pen.Width = 0
  canvas.Font.Color = rgbToColor(255,255,255)
end

local animTimer = createTimer(form)
animTimer.Interval = 16
animTimer.OnTimer = function()
  if form and form.Handle then
    form.Invalidate()
  end
  if btnAnim and #btnAnim>0 then
    for _,b in ipairs(btnAnim) do
      local dt = 0.06
      b.anim_t = clamp(b.anim_t + (b.anim_target - b.anim_t) * dt, 0, 1)
      local r = math.floor(lerp(b.base_r, b.hover_r, b.anim_t))
      local g = math.floor(lerp(b.base_g, b.hover_g, b.anim_t))
      local bl = math.floor(lerp(b.base_b, b.hover_b, b.anim_t))
      b.Color = rgbToColor(r,g,bl)
      local fs = math.floor(lerp(b.base_font, b.hover_font, b.anim_t))
      b.Font.Size = fs
    end
  end
end
animTimer.Enabled = true

local edit = createEdit(form)
edit.Left = 20
edit.Top = 18
edit.Width = 380
edit.Height = 44
edit.Font.Size = 18
edit.ReadOnly = true
edit.Color = rgbToColor(255,255,255)
edit.BorderStyle = "bsNone"
edit.Alignment = "taRightJustify"
edit.Text = ""

local resultLabel = createLabel(form)
resultLabel.Left = 20
resultLabel.Top = 72
resultLabel.Width = 380
resultLabel.Height = 34
resultLabel.Font.Size = 14
resultLabel.Font.Style = "fsBold"
resultLabel.Font.Color = rgbToColor(30,30,30)
resultLabel.Caption = "Resultado: "

local sidePanel = createPanel(form)
sidePanel.Left = 420
sidePanel.Top = 18
sidePanel.Width = 96
sidePanel.Height = form.ClientHeight - 36
sidePanel.BevelOuter = "bvNone"
sidePanel.Color = rgbToColor(255,255,255)
sidePanel.BorderStyle = "bsNone"

local memLabel = createLabel(sidePanel)
memLabel.Left = 8
memLabel.Top = 8
memLabel.Width = 80
memLabel.Caption = "Mem: 0"
memLabel.Font.Size = 10

local historyLabel = createLabel(sidePanel)
historyLabel.Left = 8
historyLabel.Top = 28
historyLabel.Width = 80
historyLabel.Caption = "Historial"
historyLabel.Font.Size = 9

local historyList = createListBox(sidePanel)
historyList.Left = 8
historyList.Top = 48
historyList.Width = 80
historyList.Height = sidePanel.Height - 56

local buttons = {
  {"7","8","9","/","MC"},
  {"4","5","6","*","M+"},
  {"1","2","3","-","M-"},
  {"0",".","^","+","MS"},
  {"("," )","%","=","C"},
  {"←","sin","cos","sqrt","log"}
}

local btns = {}
btnAnim = {}
local top0 = 116
local left0 = 20
local w = 86
local h = 40
local gapX = 10
local gapY = 10

local function makeButton(cap, l, t, width, height)
  local b = createButton(form)
  b.Caption = cap
  b.Left = l
  b.Top = t
  b.Width = width
  b.Height = height
  b.Font.Size = 12
  b.Font.Name = "Segoe UI"
  b.Flat = true
  b.Bevel = 0
  b.ParentColor = false
  local baseHex = "#FFFFFF"
  local hoverHex = "#FFF0FB"
  local br,bg,bb = hexToRgb(baseHex)
  local hr,hg,hb = hexToRgb(hoverHex)
  b.Color = rgbToColor(br,bg,bb)
  b.anim_t = 0
  b.anim_target = 0
  b.base_r, b.base_g, b.base_b = br,bg,bb
  b.hover_r, b.hover_g, b.hover_b = hr,hg,hb
  b.base_font = 12
  b.hover_font = 13
  b.OnMouseEnter = function()
    b.anim_target = 1
  end
  b.OnMouseLeave = function()
    b.anim_target = 0
  end
  b.Bevel = 1
  return b
end

local function appendToEdit(s)
  edit.Text = edit.Text .. s
end

local function setResultText(t)
  resultLabel.Caption = "Resultado: " .. tostring(t)
  resultLabel.Font.Color = rgbToColor(10,10,10)
end

local function addToHistory(expr,res)
  local s = expr .. " = " .. tostring(res)
  historyList.Items.Insert(0,s)
  if historyList.Items.Count > 80 then historyList.Items.Delete(historyList.Items.Count-1) end
end

local memoryValue = 0

local function evaluateCurrent()
  local expr = edit.Text
  if expr == "" then
    setResultText("nada")
    return
  end
  local ok,res_or_err = safe_eval(expr)
  if ok then
    setResultText(res_or_err)
    addToHistory(expr,res_or_err)
  else
    setResultText("Error: " .. tostring(res_or_err))
  end
end

local function onButtonClick(btnCaption)
  if btnCaption == "=" then evaluateCurrent(); return end
  if btnCaption == "C" then edit.Text = ""; setResultText(""); return end
  if btnCaption == "←" then edit.Text = edit.Text:sub(1, #edit.Text-1); return end
  if btnCaption == "MS" then
    local ok,res = safe_eval(edit.Text)
    if ok and type(res) == "number" then memoryValue = res; memLabel.Caption = "Mem: "..tostring(memoryValue) end
    return
  end
  if btnCaption == "MR" then edit.Text = edit.Text .. tostring(memoryValue); return end
  if btnCaption == "MC" then memoryValue = 0; memLabel.Caption = "Mem: 0"; return end
  if btnCaption == "M+" then
    local ok,res = safe_eval(edit.Text)
    if ok and type(res)=="number" then memoryValue = memoryValue + res; memLabel.Caption = "Mem: "..tostring(memoryValue) end
    return
  end
  if btnCaption == "M-" then
    local ok,res = safe_eval(edit.Text)
    if ok and type(res)=="number" then memoryValue = memoryValue - res; memLabel.Caption = "Mem: "..tostring(memoryValue) end
    return
  end
  if allowed_funcs[btnCaption] then appendToEdit(btnCaption .. "("); return end
  if btnCaption == " )" then appendToEdit(")"); return end
  appendToEdit(btnCaption)
end

for row=1,#buttons do
  for col=1,#buttons[row] do
    local cap = buttons[row][col]
    local leftPos = left0 + (col-1)*(w + gapX)
    local topPos = top0 + (row-1)*(h + gapY)
    local b = makeButton(cap, leftPos, topPos, w, h)
    b.OnClick = (function(c) return function() onButtonClick(c) end end)(cap)
    table.insert(btns,b)
    table.insert(btnAnim,b)
  end
end

historyList.OnDblClick = function()
  local idx = historyList.ItemIndex
  if idx >= 0 then
    local line = historyList.Items[idx]
    local expr = line:match("^(.-)%s*=%s*")
    if expr then edit.Text = expr end
  end
end

edit.OnDblClick = function()
  edit.ReadOnly = false
  edit.SetFocus()
end
edit.OnExit = function()
  edit.ReadOnly = true
end

if edit.OnKeyPress then
  edit.OnKeyPress = function(sender, key)
    if key == 13 then evaluateCurrent() end
  end
end

form.OnClose = function() form = nil end
form.Show()
