local _, ns = ...

local Layout = ns.Layout

-- Health and power can be secret values, so they only ever go straight into the widgets.
-- Never compare, test or do arithmetic on them here.
local SMOOTH = Enum.StatusBarInterpolation.ExponentialEaseOut
local IMMEDIATE = Enum.StatusBarInterpolation.Immediate

local SLIDE_DURATION = 0.25

-- Alpha 0 at empty and 1 above it, so an empty bar shows no sliver of its slanted cap.
local VISIBLE_ABOVE_ZERO = C_CurveUtil.CreateCurve()
VISIBLE_ABOVE_ZERO:SetType(Enum.LuaCurveType.Step)
VISIBLE_ABOVE_ZERO:AddPoint(0, 0)
VISIBLE_ABOVE_ZERO:AddPoint(0.001, 1)

-- Incoming heals take the bar's own color mixed this far toward the dark backing, so they read as
-- the same color but apart from the health in front of them. Absorbs are blue.
local HEAL_SHADE = 0.4
local BACKING = { 0.075, 0.09, 0.125 }
local ABSORB_COLOR = { 0.35, 0.72, 1.00 }
local GLOW_COLOR = CreateColor(1, 1, 1, 1)
local CLEAR = CreateColor(0, 0, 0, 0)

local PREDICTION_EVENTS = {
	UNIT_HEAL_PREDICTION = true,
	UNIT_ABSORB_AMOUNT_CHANGED = true,
	UNIT_HEAL_ABSORB_AMOUNT_CHANGED = true,
}

local function SetBarColor(bar, r, g, b)
	bar:SetStatusBarColor(r, g, b)
	bar.cap:SetVertexColor(r, g, b)
	if bar.wedge then
		bar.wedge:SetVertexColor(r, g, b)
	end
	local heal = bar.heal
	if heal then
		r = r + (BACKING[1] - r) * HEAL_SHADE
		g = g + (BACKING[2] - g) * HEAL_SHADE
		b = b + (BACKING[3] - b) * HEAL_SHADE
		heal:SetStatusBarColor(r, g, b)
		heal.cap:SetVertexColor(r, g, b)
	end
end

-- Shows art from left to right across the texture, turned upside down for a flipped frame.
local function SetArtCoords(texture, left, right, flipped)
	texture:SetTexCoord(left, right, flipped and 1 or 0, flipped and 0 or 1)
end

-- The fill's own pieces (cap, inner end) carry the fill's shading, a gloss over the top half. The fill
-- itself isn't turned over on a flipped bar, so these can't be either: a flipped bar uses art with the
-- shape turned upside down and the gloss still on top (generate_art.py's flip_shape).
local function FillPieceArt(fileName, flipped)
	return flipped and fileName .. "Flipped" or fileName
end

-- A triangle riding on the fill's moving edge gives it the same slant as the bar's outline.
-- The pieces meet edge to edge: an overlap would show as a line at the resting opacity.
local function CreateFillCap(bar, spec, side, flipped)
	local fill = bar:GetStatusBarTexture()
	local cap = ns.CreateArt(bar, "ARTWORK", FillPieceArt("BarFillCap", flipped))
	cap:SetWidth(spec.capWidth)
	if side < 0 then
		cap:SetPoint("TOPRIGHT", fill, "TOPLEFT")
		cap:SetPoint("BOTTOMRIGHT", fill, "BOTTOMLEFT")
		SetArtCoords(cap, 1, 0, false)
	else
		cap:SetPoint("TOPLEFT", fill, "TOPRIGHT")
		cap:SetPoint("BOTTOMLEFT", fill, "BOTTOMRIGHT")
		SetArtCoords(cap, 0, 1, false)
	end
	bar.cap = cap
end

local bars = {}

local function CreateArtSlices(parent, layer, fileName, side, art, flipped)
	local quad = art.width
	-- The middle reads a narrow band and only ever stretches. Squeezing a wider strip into a short
	-- bar would blur the border into dark notches.
	local ranges = {
		{ 0, art.sliceInner },
		{ art.sliceInner, art.sliceInner + 4 },
		{ art.sliceTip, quad },
	}
	local slices = {}
	for i, range in ipairs(ranges) do
		local slice = ns.CreateArt(parent, layer, fileName)
		local left, right = range[1] / quad, range[2] / quad
		if side < 0 then
			SetArtCoords(slice, right, left, flipped)
		else
			SetArtCoords(slice, left, right, flipped)
		end
		slices[i] = slice
	end
	return slices
end

local function LayoutArtSlices(slices, button, growth, centerDistance, height)
	local art = button.spec.art
	local edges = { art.start, art.start + art.sliceInner, art.start + art.sliceTip + growth, art.start + art.width + growth }
	for i, slice in ipairs(slices) do
		slice:SetSize(edges[i + 1] - edges[i], height or Layout.barQuadHeight)
		slice:ClearAllPoints()
		slice:SetPoint("CENTER", button.body, "CENTER", button.side * ((edges[i] + edges[i + 1]) / 2 - centerDistance), 0)
	end
end

-- Applies the width setting: the click area, the visible body, the art and the fill.
local function LayoutBar(button)
	local spec, side, role = button.spec, button.side, button.role
	local growth = ns.GetBarGrowth(spec, role)
	local tip = spec.tip + growth
	local width = tip - spec.hitInner
	local centerDistance = (tip + spec.hitInner) / 2
	local shift = ns.GetBarShift(spec, role)
	-- A flipped frame is mirrored round the orb's centre, onto its bottom half.
	local y = button.flipped and -spec.yCenter or spec.yCenter

	button:SetSize(width, spec.height)
	button:ClearAllPoints()
	button:SetPoint("CENTER", ns.root, "CENTER", side * (centerDistance + shift), y)

	local body = button.body
	body:SetSize(width, spec.height)
	body:ClearAllPoints()
	body:SetPoint("CENTER", button.visualParent, "CENTER", side * (centerDistance + shift), y)

	LayoutArtSlices(button.backSlices, button, growth, centerDistance)
	LayoutArtSlices(button.frameSlices, button, growth, centerDistance)
	if button.glowSlices then
		LayoutArtSlices(button.glowSlices, button, growth, centerDistance, Layout.glowQuadHeight)
	end

	local fillOuter = spec.fillOuter + growth
	button.bar:SetSize(fillOuter - spec.fillInner, spec.fillHeight)
	button.bar:ClearAllPoints()
	button.bar:SetPoint("CENTER", body, "CENTER", side * ((fillOuter + spec.fillInner) / 2 - centerDistance), 0)

	local prediction = button.prediction
	if prediction then
		prediction.heal:SetWidth(fillOuter - spec.fillInner)
		prediction.absorb:SetWidth(fillOuter - spec.fillInner)
	end

	if button.nameText then
		button.nameText.box:SetWidth(width - button.nameReserved)
		ns.RefreshName(button.nameText)
	end
end

-- Unit tooltips -----------------------------------------------------------------------------------

-- Hovering a click area shows its unit's tooltip, as Blizzard's unit frames do. hideKey is the profile
-- switch on that frame's tab that keeps it hidden in combat. While the tooltip is ours, GameTooltip calls
-- the owner's UpdateTooltip every so often, which keeps it current (a new target, combat starting).
local hoveredButton

local function HideOwnTooltip(button)
	button.UpdateTooltip = nil
	if GameTooltip:GetOwner() == button then
		GameTooltip:Hide()
	end
end

local function ShowUnitTooltip(button)
	local unit = button:GetAttribute("unit")
	if not unit or not UnitExists(unit) or (ns.db[button.tooltipHideKey] and InCombatLockdown()) then
		HideOwnTooltip(button)
		return
	end
	GameTooltip_SetDefaultAnchor(GameTooltip, button)
	if GameTooltip:SetUnit(unit) then
		button.UpdateTooltip = ShowUnitTooltip
	else
		button.UpdateTooltip = nil
	end
end

local function OnTooltipEnter(button)
	hoveredButton = button
	ShowUnitTooltip(button)
end

local function OnTooltipLeave(button)
	if hoveredButton == button then
		hoveredButton = nil
	end
	button.UpdateTooltip = nil
	if GameTooltip:GetOwner() == button then
		GameTooltip:FadeOut()
	end
end

-- Combat lockdown only starts after PLAYER_REGEN_DISABLED, so the tooltip goes here rather than waiting
-- for its next update. When combat ends it comes back if the mouse is still on the frame.
local tooltipEvents = CreateFrame("Frame")
tooltipEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
tooltipEvents:RegisterEvent("PLAYER_REGEN_ENABLED")
tooltipEvents:SetScript("OnEvent", function(_, event)
	local button = hoveredButton
	if not button or not ns.db then
		return
	end
	if event == "PLAYER_REGEN_DISABLED" then
		if ns.db[button.tooltipHideKey] then
			HideOwnTooltip(button)
		end
	elseif button:IsVisible() and button:IsMouseOver() then
		ShowUnitTooltip(button)
	end
end)

function ns.AddUnitTooltip(button, hideKey)
	button.tooltipHideKey = hideKey
	button:HookScript("OnEnter", OnTooltipEnter)
	button:HookScript("OnLeave", OnTooltipLeave)
end

-- role is "player" or "target", and the bar goes on that frame's side of the orb (ns.GetSide): -1 for
-- the left wing and 1 for the right. The bar is two separate things. The secure
-- button is an invisible click area: left click targets the unit, right click opens its menu.
-- Secure frames can't move in combat, so everything visible lives on a plain "body" frame beside it,
-- under visualParent, which is free to slide.
local function CreateBar(name, unit, spec, role, visualParent)
	local side = ns.GetSide(role)
	local flipped = ns.IsFlipped(role)
	local button = CreateFrame("Button", name, ns.root, "SecureUnitButtonTemplate")
	button:SetFrameStrata("LOW")
	button:SetFrameLevel(ns.Level.bar)
	button:RegisterForClicks("AnyUp")
	button:SetAttribute("unit", unit)
	button:SetAttribute("*type1", "target")
	button:SetAttribute("*type2", "togglemenu")
	ns.AddUnitTooltip(button, role == "player" and "hidePlayerTooltipInCombat" or "hideTargetTooltipInCombat")

	local body = CreateFrame("Frame", nil, visualParent)
	body:SetFrameLevel(ns.Level.bar)

	local bar = CreateFrame("StatusBar", nil, body)
	bar:SetStatusBarTexture(ns.Media("BarFill"))
	-- Fill grows away from the orb, so the left wing runs right to left.
	bar:SetFillStyle(Enum.StatusBarFillStyle.StandardNoRangeFill)
	bar:SetReverseFill(side < 0)

	CreateFillCap(bar, spec, side, flipped)

	if spec.wedgeWidth then
		local wedge = ns.CreateArt(bar, "ARTWORK", FillPieceArt(spec.wedgeArt, flipped))
		wedge:SetWidth(spec.wedgeWidth)
		if side < 0 then
			wedge:SetPoint("TOPLEFT", bar, "TOPRIGHT")
			wedge:SetPoint("BOTTOMLEFT", bar, "BOTTOMRIGHT")
			SetArtCoords(wedge, 1, 0, false)
		else
			wedge:SetPoint("TOPRIGHT", bar, "TOPLEFT")
			wedge:SetPoint("BOTTOMRIGHT", bar, "BOTTOMLEFT")
			SetArtCoords(wedge, 0, 1, false)
		end
		bar.wedge = wedge
	end

	-- The double border sits above the fill.
	local overlay = CreateFrame("Frame", nil, body)
	overlay:SetAllPoints()
	overlay:SetFrameLevel(bar:GetFrameLevel() + 1)

	button.spec = spec
	button.side = side
	button.role = role
	-- Texts and icons were laid out for the frame's usual side, and flip left to right on the other.
	button.mirrored = ns.IsMirrored(role)
	-- And top to bottom when the frame is turned upside down under the orb.
	button.flipped = flipped
	button.visualParent = visualParent
	button.body = body
	button.bar = bar
	button.overlay = overlay
	button.backSlices = CreateArtSlices(body, "BACKGROUND", spec.back, side, spec.art, flipped)
	button.frameSlices = CreateArtSlices(overlay, "ARTWORK", spec.frame, side, spec.art, flipped)
	bars[#bars + 1] = button
	return button
end

-- The pet and target of target bars stop their click area short of the slanted end nearest the orb.
local function InsetInnerEnd(button)
	local inset = button.spec.hitInset
	if button.side < 0 then
		button:SetHitRectInsets(0, inset, 0, 0)
	else
		button:SetHitRectInsets(inset, 0, 0, 0)
	end
end

-- Places a text by anchors written for the frame's usual side and place, flipped left to right on the
-- other side and top to bottom under the orb.
local function PlaceSided(text, button, point, relativeTo, relativePoint, x, y)
	local mirrored, flipped = button.mirrored, button.flipped
	-- A name in a box lays itself out against the box's edge; flipped, it hangs from the top one.
	text.hangsDown = flipped
	ns.PlaceText(text, ns.FlipPoint(point, mirrored, flipped), relativeTo, ns.FlipPoint(relativePoint, mirrored, flipped),
		mirrored and -x or x, flipped and -y or y)
end

-- A health or power value at a point of the bar written for the frame's usual side.
local function CreateSidedValueText(button, key, point)
	return ns.CreateValueText(button.overlay, key, button.body, ns.MirrorPoint(point, button.mirrored), button, button.mirrored)
end

-- The low health glow, behind the bar's back so only the part outside its outline shows.
local function AddLowHealthGlow(button)
	local slices = CreateArtSlices(button.body, "BACKGROUND", button.spec.glow, button.side, button.spec.art, button.flipped)
	for _, slice in ipairs(slices) do
		slice:SetDrawLayer("BACKGROUND", -8)
		ns.AddLowHealthGlow(slice)
	end
	button.glowSlices = slices
end

-- Name and level sit above the bar (below it, flipped), so they're capped to its width rather than
-- running under the orb.
local function PlaceName(text, button, spec, reserved)
	PlaceSided(text, button, "BOTTOM", button.body, "TOP", spec.x, spec.y)
	button.nameText = text
	button.nameReserved = reserved
end

local function UpdateHealth(bar, unit, interpolation)
	bar:SetMinMaxValues(0, UnitHealthMax(unit))
	bar:SetValue(UnitHealth(unit), interpolation)
	-- A slanted fill would still show a sliver of the corner at zero or ghost health.
	bar:SetShown(not UnitIsDeadOrGhost(unit))
end

-- Hides everything on the near side of the previous bar's cap slant. Below 100% opacity each texture
-- fades on its own, so anything under that cap would show through it: an empty segment's cap sitting
-- right on it, or the square start of a segment's fill. The mask art starts with the cap's exact
-- complement and is solid after it, for MASK_REACH cap widths, past where a segment can reach.
--
-- In game, masks anchored to another frame's texture, given texture coordinates or relying on
-- clamping hid everything they touched. So, like the orb's masks, each one sits on its own frame and
-- shows its whole art: the segment starts exactly where the cap before it does, and each wing has
-- its own art rather than a mirrored one.
local MASK_REACH = 32 -- generate_art.py's MASK_REACH

local function MaskBehindCap(segment, spec, side, flipped)
	local mask = segment:CreateMaskTexture(nil, "ARTWORK")
	-- Masks can't take texture coordinates (see above), so a flipped bar has art of its own, turned over.
	local art = (side < 0 and "BarFillMaskLeft" or "BarFillMaskRight") .. (flipped and "Flipped" or "")
	mask:SetTexture(ns.Media(art), "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	mask:SetSize(spec.capWidth * MASK_REACH, spec.fillHeight)
	if side < 0 then
		mask:SetPoint("TOPRIGHT", segment, "TOPRIGHT")
	else
		mask:SetPoint("TOPLEFT", segment, "TOPLEFT")
	end
	segment:GetStatusBarTexture():AddMaskTexture(mask)
	segment.cap:AddMaskTexture(mask)
	segment.mask = mask
end

-- A bar as wide as the health bar whose fill starts where the previous one's fill ends.
local function CreatePredictionSegment(parent, level, previous, button)
	local spec, side = button.spec, button.side
	local segment = CreateFrame("StatusBar", nil, parent)
	segment:SetFrameLevel(level)
	segment:SetStatusBarTexture(ns.Media("BarFill"))
	segment:SetFillStyle(Enum.StatusBarFillStyle.StandardNoRangeFill)
	segment:SetReverseFill(side < 0)
	segment:SetHeight(spec.fillHeight)
	local fill = previous:GetStatusBarTexture()
	if side < 0 then
		segment:SetPoint("RIGHT", fill, "LEFT")
	else
		segment:SetPoint("LEFT", fill, "RIGHT")
	end
	CreateFillCap(segment, spec, side, button.flipped)
	MaskBehindCap(segment, spec, side, button.flipped)
	return segment
end

-- A glow over the bar's slanted outer end, faded in when one of the amounts was cut short there.
local function CreateEndGlow(parent, button)
	local spec, side = button.spec, button.side
	local glow = ns.CreateArt(parent, "ARTWORK", "BarEndGlow")
	glow:SetBlendMode("ADD")
	glow:SetWidth(spec.capWidth * 2)
	if side < 0 then
		glow:SetPoint("TOPLEFT", button.bar, "TOPLEFT", -spec.capWidth, 0)
		glow:SetPoint("BOTTOMLEFT", button.bar, "BOTTOMLEFT", -spec.capWidth, 0)
		SetArtCoords(glow, 1, 0, button.flipped)
	else
		glow:SetPoint("TOPRIGHT", button.bar, "TOPRIGHT", spec.capWidth, 0)
		glow:SetPoint("BOTTOMRIGHT", button.bar, "BOTTOMRIGHT", spec.capWidth, 0)
		SetArtCoords(glow, 0, 1, button.flipped)
	end
	glow:SetVertexColor(CLEAR:GetRGBA())
	return glow
end

-- Incoming heals, then absorbs after them, carried on from the end of the health fill. The amounts
-- can be secret, so addon code can't add them up or compare them with the missing health. The
-- client's calculator clamps them instead, and each goes into a full width bar that starts where
-- the one before it ends. A clip at the bar's end catches the moment the health is still sliding.
local predictionButtons = {}

local function CreatePrediction(button, unit)
	if not CreateUnitHealPredictionCalculator then
		return
	end
	button.unit = unit
	predictionButtons[#predictionButtons + 1] = button
	local spec, side, bar, body = button.spec, button.side, button.bar, button.body
	local level = body:GetFrameLevel()

	local clip = CreateFrame("Frame", nil, body)
	clip:SetFrameLevel(level + 1)
	clip:SetClipsChildren(true)
	if side < 0 then
		clip:SetPoint("TOPLEFT", bar, "TOPLEFT", -spec.capWidth, 0)
		clip:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT")
	else
		clip:SetPoint("TOPLEFT", bar, "TOPLEFT")
		clip:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", spec.capWidth, 0)
	end

	-- Each piece is masked off behind the cap of the one before it, so it starts on that slant and
	-- an empty piece's cap doesn't show at all, whatever the frame's opacity.
	local heal = CreatePredictionSegment(clip, level + 2, bar, button)
	local absorb = CreatePredictionSegment(clip, level + 1, heal, button)
	absorb:SetStatusBarColor(ABSORB_COLOR[1], ABSORB_COLOR[2], ABSORB_COLOR[3])
	absorb.cap:SetVertexColor(ABSORB_COLOR[1], ABSORB_COLOR[2], ABSORB_COLOR[3])
	bar:SetFrameLevel(level + 3)

	local glowFrame = CreateFrame("Frame", nil, clip)
	glowFrame:SetAllPoints()
	glowFrame:SetFrameLevel(level + 4)
	button.overlay:SetFrameLevel(level + 5)

	local calculator = CreateUnitHealPredictionCalculator()
	calculator:SetIncomingHealClampMode(Enum.UnitIncomingHealClampMode.MissingHealth)
	calculator:SetIncomingHealOverflowPercent(1)
	-- Despite the name, this one takes the incoming heals off the missing health first.
	calculator:SetDamageAbsorbClampMode(Enum.UnitDamageAbsorbClampMode.MissingHealth)

	bar.heal = heal
	button.prediction = {
		frame = clip,
		heal = heal,
		absorb = absorb,
		healGlow = CreateEndGlow(glowFrame, button),
		absorbGlow = CreateEndGlow(glowFrame, button),
		calculator = calculator,
	}
end

local function UpdatePrediction(button, unit, interpolation)
	local prediction = button.prediction
	if not prediction then
		return
	end
	if not ns.db.showHealPrediction then
		prediction.frame:Hide()
		return
	end
	local calculator = prediction.calculator
	UnitGetDetailedHealPrediction(unit, nil, calculator)
	local heals, _, _, healsClamped = calculator:GetIncomingHeals()
	local absorbs, absorbsClamped = calculator:GetDamageAbsorbs()
	local maxHealth = UnitHealthMax(unit)
	prediction.heal:SetMinMaxValues(0, maxHealth)
	prediction.heal:SetValue(heals, interpolation)
	prediction.absorb:SetMinMaxValues(0, maxHealth)
	prediction.absorb:SetValue(absorbs, interpolation)
	-- One glow or the other, never both: the flags can be secret, so the client picks between
	-- colors. Clear when heals were cut short, since then no absorb shows anyway.
	prediction.healGlow:SetVertexColorFromBoolean(healsClamped, GLOW_COLOR, CLEAR)
	prediction.absorbGlow:SetVertexColorFromBoolean(healsClamped, CLEAR, GLOW_COLOR)
	prediction.absorbGlow:SetAlphaFromBoolean(absorbsClamped, 1, 0)
	prediction.frame:SetShown(not UnitIsDeadOrGhost(unit))
end

-- Turns heal and absorb prediction on or off for every bar that has it. Nothing here is protected,
-- so this works in combat.
function ns.UpdateHealPredictionShown()
	for _, button in ipairs(predictionButtons) do
		if UnitExists(button.unit) then
			UpdatePrediction(button, button.unit, IMMEDIATE)
		else
			button.prediction.frame:SetShown(ns.db.showHealPrediction)
		end
	end
end

function ns.SetHealPredictionShown(shown)
	ns.db.showHealPrediction = shown
	ns.UpdateHealPredictionShown()
end

local function RegisterPredictionEvents(button, unit)
	if button.prediction then
		for event in pairs(PREDICTION_EVENTS) do
			button.bar:RegisterUnitEvent(event, unit)
		end
	end
end

local function UpdatePower(bar, unit, interpolation)
	local powerType, powerToken = UnitPowerType(unit)
	if not powerType then
		return
	end
	SetBarColor(bar, ns.GetPowerColor(powerToken))
	bar:SetMinMaxValues(0, UnitPowerMax(unit, powerType))
	bar:SetValue(UnitPower(unit, powerType), interpolation)
	bar.cap:SetAlpha(UnitPowerPercent(unit, powerType, false, VISIBLE_ABOVE_ZERO))
end

-- nil unless the unit is a friendly player whose class can be read.
local function GetFriendlyClassColor(unit)
	if UnitIsFriend("player", unit) and UnitIsPlayer(unit) then
		return ns.GetUnitClassColor(unit)
	end
end

local function UpdateTargetColor(bar, unit)
	if not UnitIsConnected(unit) or UnitIsTapDenied(unit) then
		local color = ns.Colors.disabled
		SetBarColor(bar, color[1], color[2], color[3])
		return
	end
	local classColor = GetFriendlyClassColor(unit)
	if classColor then
		SetBarColor(bar, classColor.r, classColor.g, classColor.b)
	else
		local r, g, b = UnitSelectionColor(unit)
		SetBarColor(bar, r, g, b)
	end
end

local function CreatePlayerName(button)
	local overlay = button.overlay
	local name = ns.CreateNameText(overlay, "playerName", button)
	PlaceName(name, button, ns.Text.playerName, 0)

	local function Update()
		local classColor = ns.GetUnitClassColor("player")
		if classColor then
			ns.SetTextColor(name, classColor.r, classColor.g, classColor.b)
		end
		local firstName, surname = UnitName("player")
		ns.ShowName(name, firstName, surname, UnitEffectiveLevel("player"))
	end

	overlay:RegisterUnitEvent("UNIT_NAME_UPDATE", "player")
	overlay:RegisterUnitEvent("UNIT_LEVEL", "player")
	overlay:RegisterEvent("PLAYER_LEVEL_UP")
	overlay:RegisterEvent("PLAYER_ENTERING_WORLD")
	overlay:SetScript("OnEvent", Update)
end

local function CreatePlayerHealth()
	local button = CreateBar("DibsUIPlayerHealth", "player", Layout.health, "player", ns.root)
	AddLowHealthGlow(button)
	local bar = button.bar
	CreatePrediction(button, "player")
	local color = ns.Colors.playerHealth
	SetBarColor(bar, color[1], color[2], color[3])

	local left = CreateSidedValueText(button, "playerLeft", "LEFT")
	local right = CreateSidedValueText(button, "playerRight", "RIGHT")

	bar:RegisterUnitEvent("UNIT_HEALTH", "player")
	bar:RegisterUnitEvent("UNIT_MAXHEALTH", "player")
	bar:RegisterEvent("PLAYER_ENTERING_WORLD")
	bar:RegisterEvent("PLAYER_DEAD")
	bar:RegisterEvent("PLAYER_ALIVE")
	bar:RegisterEvent("PLAYER_UNGHOST")
	RegisterPredictionEvents(button, "player")
	bar:SetScript("OnEvent", function(self, event)
		-- Updating the health here too would cut short a slide that's still under way.
		if PREDICTION_EVENTS[event] then
			UpdatePrediction(button, "player", SMOOTH)
			return
		end
		local interpolation = event == "UNIT_HEALTH" and SMOOTH or IMMEDIATE
		UpdateHealth(self, "player", interpolation)
		UpdatePrediction(button, "player", interpolation)
		ns.ShowValue(left, "player")
		ns.ShowValue(right, "player")
	end)

	CreatePlayerName(button)
end

-- Name and level above the bar, and Blizzard's happiness icon, which keeps itself up to date and
-- hides for pets that aren't a hunter's. It only needs telling when there's a new pet to show.
local function CreatePetName(button)
	local overlay = button.overlay
	local nameSpec = ns.Text.petName
	local name = ns.CreateText(overlay, "petName", button)
	PlaceSided(name, button, "BOTTOM", button.body, "TOP", nameSpec.x, nameSpec.y)

	local iconSpec = ns.Text.petHappiness
	local happiness = CreateFrame("Frame", nil, overlay, "PetFrameHappinessTemplate")
	happiness:SetSize(iconSpec.size, iconSpec.size)
	local corner = ns.FlipPoint("BOTTOMLEFT", button.mirrored, button.flipped)
	happiness:SetPoint(corner, button.body, corner, button.mirrored and -iconSpec.x or iconSpec.x, button.flipped and -iconSpec.y or iconSpec.y)

	overlay:RegisterUnitEvent("UNIT_NAME_UPDATE", "pet")
	overlay:RegisterUnitEvent("UNIT_LEVEL", "pet")
	overlay:RegisterUnitEvent("UNIT_PET", "player")
	overlay:RegisterEvent("PET_UI_UPDATE")
	overlay:RegisterEvent("PLAYER_ENTERING_WORLD")
	overlay:SetScript("OnEvent", function()
		if UnitExists("pet") then
			name:SetFormattedText("%s |cffffff00%d|r", UnitName("pet"), UnitEffectiveLevel("pet"))
			happiness:UpdateHappiness()
		end
	end)
end

local function CreatePetHealth()
	local spec = Layout.pet
	local button = CreateBar("DibsUIPetHealth", "pet", spec, "player", ns.root)
	AddLowHealthGlow(button)
	InsetInnerEnd(button)
	local bar = button.bar
	local color = ns.Colors.playerHealth
	SetBarColor(bar, color[1], color[2], color[3])

	local health = ns.CreateValueText(button.overlay, "petCenter", button.body, "CENTER", button)

	bar:RegisterUnitEvent("UNIT_HEALTH", "pet")
	bar:RegisterUnitEvent("UNIT_MAXHEALTH", "pet")
	bar:RegisterUnitEvent("UNIT_PET", "player")
	bar:RegisterEvent("PET_UI_UPDATE")
	bar:RegisterEvent("PLAYER_ENTERING_WORLD")
	bar:SetScript("OnEvent", function(self, event)
		local hasPet = ns.db.showPet and UnitExists("pet")
		button.body:SetShown(hasPet)
		if not hasPet then
			return
		end
		local interpolation = event == "UNIT_HEALTH" and SMOOTH or IMMEDIATE
		UpdateHealth(self, "pet", interpolation)
		ns.ShowValue(health, "pet")
	end)

	CreatePetName(button)

	-- Switched off, the pet bar stays hidden whether there's a pet or not. Its click area is a secure
	-- button, so this can't change in combat.
	function ns.UpdatePetShown()
		if ns.db.showPet then
			RegisterUnitWatch(button)
		else
			UnregisterUnitWatch(button)
			button:Hide()
		end
		bar:GetScript("OnEvent")(bar, "PET_UI_UPDATE")
	end
	ns.UpdatePetShown()
end

-- Class color for friendly players, reaction color for friendly NPCs, otherwise the default white.
local function UpdateTargetNameColor(name, unit)
	local classColor = GetFriendlyClassColor(unit)
	if classColor then
		ns.SetTextColor(name, classColor.r, classColor.g, classColor.b)
	elseif UnitIsFriend("player", unit) then
		local r, g, b = UnitSelectionColor(unit)
		ns.SetTextColor(name, r, g, b)
	else
		ns.SetTextColor(name, 1, 1, 1)
	end
end

local function UpdateTargetLevel(level, unit)
	local effectiveLevel = UnitEffectiveLevel(unit)
	level:SetText(effectiveLevel > 0 and effectiveLevel or "??")
	-- Grey, green, yellow, orange or red.
	local color = GetDifficultyColor(C_PlayerInfo.GetContentDifficultyCreatureForPlayer(unit))
	ns.SetTextColor(level, color.r, color.g, color.b)
end

local function CreateTargetName(button)
	local overlay = button.overlay

	local level = ns.CreateText(overlay, "targetLevel", button)
	PlaceSided(level, button, "BOTTOMRIGHT", button.body, "TOPRIGHT", ns.Text.targetLevel.x, ns.Text.targetLevel.y)

	-- Leaves room each side so a long name stays centred and clear of the level.
	local name = ns.CreateNameText(overlay, "targetName", button)
	PlaceName(name, button, ns.Text.targetName, 60)

	overlay:RegisterUnitEvent("UNIT_NAME_UPDATE", "target")
	overlay:RegisterUnitEvent("UNIT_FACTION", "target")
	overlay:RegisterUnitEvent("UNIT_LEVEL", "target")
	overlay:RegisterEvent("PLAYER_LEVEL_UP")
	overlay:RegisterEvent("RAID_TARGET_UPDATE")
	overlay:RegisterEvent("PLAYER_TARGET_CHANGED")
	overlay:RegisterEvent("PLAYER_ENTERING_WORLD")
	overlay:SetScript("OnEvent", function()
		if not UnitExists("target") then
			return
		end
		local firstName, surname = UnitName("target")
		ns.ShowName(name, firstName, surname, nil, GetRaidTargetIndex("target"))
		UpdateTargetNameColor(name, "target")
		UpdateTargetLevel(level, "target")
	end)
end

-- The visible target bars sit on this plain frame, which slides out from under the ring when a
-- target is selected and back in when it's cleared.
local function CreateTargetWing()
	local clip = CreateFrame("Frame", nil, ns.root)
	clip:SetFrameLevel(ns.Level.bar)
	clip:SetClipsChildren(true)
	local wing = CreateFrame("Frame", nil, clip)
	wing:SetFrameLevel(ns.Level.bar)

	local offset, startOffset, endOffset, elapsed = 0, 0, 0, 0

	-- The target's side of the orb, and where its clip starts, past the ring.
	local side = ns.GetSide("target")
	local function GetClipInner()
		return Layout.wingClipInner
	end

	local function SetOffset(value)
		offset = value
		wing:ClearAllPoints()
		wing:SetPoint("CENTER", ns.root, "CENTER", value, 0)
	end

	-- Far enough for everything on the wing to end up past the clip edge, towards the orb.
	local function GetTuckedOffset()
		return side * (GetClipInner() - ns.GetBarReach(ns.db.showTargetOfTarget and Layout.pet or Layout.health, "target"))
	end

	local function OnUpdate(_, delta)
		elapsed = elapsed + delta
		local progress = math.min(elapsed / SLIDE_DURATION, 1)
		local eased = 1 - (1 - progress) ^ 3
		SetOffset(startOffset + (endOffset - startOffset) * eased)
		if progress >= 1 then
			clip:SetScript("OnUpdate", nil)
			wing:SetShown(endOffset == 0)
		end
	end

	local function SlideTo(value)
		startOffset, endOffset, elapsed = offset, value, 0
		wing:Show()
		clip:SetScript("OnUpdate", OnUpdate)
	end

	local function Snap()
		clip:SetScript("OnUpdate", nil)
		local hasTarget = UnitExists("target")
		SetOffset(hasTarget and 0 or GetTuckedOffset())
		wing:SetShown(hasTarget)
	end

	local hasTarget = false

	clip:RegisterEvent("PLAYER_ENTERING_WORLD")
	clip:RegisterEvent("PLAYER_TARGET_CHANGED")
	clip:SetScript("OnEvent", function(_, event)
		local exists = UnitExists("target")
		if event == "PLAYER_ENTERING_WORLD" then
			hasTarget = exists
			Snap()
		-- Swapping from one target straight to another stays put.
		elseif exists ~= hasTarget then
			hasTarget = exists
			SlideTo(exists and 0 or GetTuckedOffset())
		end
	end)

	function wing:UpdateWidth()
		-- The target of target bar reaches past the root, and the clip has to leave room for it.
		clip:ClearAllPoints()
		local inner = side * GetClipInner()
		local outer = side * (ns.GetWingReach(side) + Layout.rootMargin)
		clip:SetPoint("TOPLEFT", ns.root, "TOP", math.min(inner, outer), Layout.wingClipHeadroom)
		-- Flipped under the orb, the target's debuffs hang below it, so the clip reaches down as well.
		local bottom = ns.GetAuraPlacement("target") == "below" and -Layout.wingClipHeadroom or 0
		clip:SetPoint("BOTTOMRIGHT", ns.root, "BOTTOM", math.max(inner, outer), bottom)
		self:SetSize(ns.GetRootWidth(), ns.GetRootHeight())
		if not hasTarget then
			Snap()
		end
	end

	return wing
end

-- The secure buttons only take clicks now, and RegisterUnitWatch shows and hides them,
-- since a secure frame can't be toggled from addon code in combat.
local function CreateTargetBars(wing)
	local healthButton = CreateBar("DibsUITargetHealth", "target", Layout.health, "target", wing)
	local powerButton = CreateBar("DibsUITargetPower", "target", Layout.power, "target", wing)
	RegisterUnitWatch(healthButton)
	RegisterUnitWatch(powerButton)

	local healthText = CreateSidedValueText(healthButton, "targetRight", "RIGHT")
	local powerText = CreateSidedValueText(powerButton, "targetPowerRight", "RIGHT")

	CreateTargetName(healthButton)
	CreatePrediction(healthButton, "target")

	local health = healthButton.bar
	health:RegisterUnitEvent("UNIT_HEALTH", "target")
	health:RegisterUnitEvent("UNIT_MAXHEALTH", "target")
	health:RegisterUnitEvent("UNIT_FACTION", "target")
	health:RegisterUnitEvent("UNIT_FLAGS", "target")
	health:RegisterUnitEvent("UNIT_CONNECTION", "target")
	health:RegisterEvent("PLAYER_TARGET_CHANGED")
	health:RegisterEvent("PLAYER_ENTERING_WORLD")
	RegisterPredictionEvents(healthButton, "target")
	health:SetScript("OnEvent", function(self, event)
		if not UnitExists("target") then
			return
		end
		if PREDICTION_EVENTS[event] then
			UpdatePrediction(healthButton, "target", SMOOTH)
			return
		end
		local interpolation = event == "UNIT_HEALTH" and SMOOTH or IMMEDIATE
		UpdateHealth(self, "target", interpolation)
		UpdatePrediction(healthButton, "target", interpolation)
		UpdateTargetColor(self, "target")
		ns.ShowValue(healthText, "target")
	end)

	local power = powerButton.bar
	power:RegisterUnitEvent("UNIT_POWER_UPDATE", "target")
	power:RegisterUnitEvent("UNIT_POWER_FREQUENT", "target")
	power:RegisterUnitEvent("UNIT_MAXPOWER", "target")
	power:RegisterUnitEvent("UNIT_DISPLAYPOWER", "target")
	power:RegisterEvent("PLAYER_TARGET_CHANGED")
	power:RegisterEvent("PLAYER_ENTERING_WORLD")
	power:SetScript("OnEvent", function(self, event)
		if not UnitExists("target") then
			return
		end
		local isPowerTick = event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT"
		UpdatePower(self, "target", isPowerTick and SMOOTH or IMMEDIATE)
		ns.ShowValue(powerText, "target", (UnitPowerType("target")))
	end)
end

-- The pet bar mirrored, beyond the target's health bar, on the wing so it slides out with it.
local function CreateTargetOfTarget(wing)
	local unit = "targettarget"
	local spec = Layout.pet
	local button = CreateBar("DibsUITargetOfTarget", unit, spec, "target", wing)
	InsetInnerEnd(button)
	local bar, body, overlay = button.bar, button.body, button.overlay

	local levelSpec, nameSpec = ns.Text.totLevel, ns.Text.totName
	local level = ns.CreateText(overlay, "totLevel", button)
	PlaceSided(level, button, "BOTTOMRIGHT", body, "TOPRIGHT", levelSpec.x, levelSpec.y)

	-- Target names can be long. This keeps them over the bar and clear of the level at any width.
	local name = ns.CreateNameText(overlay, "totName", button)
	PlaceSided(name, button, "BOTTOMLEFT", body, "TOPLEFT", nameSpec.x, nameSpec.y)
	PlaceSided(name, button, "BOTTOMRIGHT", level, "BOTTOMLEFT", -3, 0)

	local function Update(interpolation)
		local exists = UnitExists(unit)
		body:SetShown(exists)
		if exists then
			UpdateHealth(bar, unit, interpolation)
			UpdateTargetColor(bar, unit)
			local firstName, surname = UnitName(unit)
			ns.ShowName(name, firstName, surname, nil, GetRaidTargetIndex(unit))
			UpdateTargetNameColor(name, unit)
			UpdateTargetLevel(level, unit)
		end
	end

	-- This unit has no events of its own, so nothing says when its health or identity changes.
	-- Blizzard's frame polls as well. This sits apart from the bar, which is hidden with no unit.
	local poller = CreateFrame("Frame", nil, ns.root)
	local sinceUpdate = 0
	poller:SetScript("OnUpdate", function(_, elapsed)
		sinceUpdate = sinceUpdate + elapsed
		if sinceUpdate >= 0.1 then
			sinceUpdate = 0
			Update(SMOOTH)
		end
	end)
	poller:RegisterEvent("PLAYER_ENTERING_WORLD")
	poller:RegisterEvent("PLAYER_TARGET_CHANGED")
	poller:RegisterUnitEvent("UNIT_TARGET", "target")
	-- Hiding the poller stops OnUpdate, but its events still arrive.
	poller:SetScript("OnEvent", function()
		if ns.db.showTargetOfTarget then
			Update(IMMEDIATE)
		end
	end)

	function ns.UpdateTargetOfTargetShown()
		local shown = ns.db.showTargetOfTarget
		poller:SetShown(shown)
		if shown then
			RegisterUnitWatch(button)
			Update(IMMEDIATE)
		else
			UnregisterUnitWatch(button)
			button:Hide()
			body:Hide()
		end
	end

	ns.UpdateTargetOfTargetShown()
end

function ns.CreateBars()
	CreatePlayerHealth()
	CreatePetHealth()
	local wing = CreateTargetWing()
	CreateTargetBars(wing)
	CreateTargetOfTarget(wing)

	function ns.UpdateBarWidths()
		wing:UpdateWidth()
		for _, button in ipairs(bars) do
			LayoutBar(button)
		end
	end

	ns.UpdateBarWidths()
end
