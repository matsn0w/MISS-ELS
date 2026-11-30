local function ToggleExtra(vehicle, extra, toggle)
    -- the vehicle may have been deleted in the meantime (#188)
    if not DoesEntityExist(vehicle) then return end

    local value = toggle and 0 or 1

    SetVehicleAutoRepairDisabled(vehicle, true)
    SetVehicleExtra(vehicle, extra, value)
end

local function ToggleMisc(vehicle, misc, toggle)
    if not DoesEntityExist(vehicle) then return end

    SetVehicleModKit(vehicle, 0)
    -- mod -1 (the stock part) shows the light, 0 hides it; same as IsVehicleMiscTurnedOn and /misc
    -- TODO: respect custom wheel setting
    SetVehicleMod(vehicle, misc, toggle and -1 or 0, false)
end

--- How loud this player hears a vehicle's warning beep (#173): full volume inside the vehicle,
--- fading out to Config.WarningBeepRange meters outside it (0 = only inside)
local function WarningBeepVolume(vehicle)
    local maxVolume = 0.2
    local ped = PlayerPedId()

    if GetVehiclePedIsIn(ped, false) == vehicle then return maxVolume end

    local range = Config.WarningBeepRange or 0.0
    if range <= 0 then return 0 end

    local distance = #(GetEntityCoords(ped) - GetEntityCoords(vehicle))

    return math.max(0, maxVolume * (1 - distance / range))
end

--- Bring one extra or misc that a stage uses in line with what should be lit right now.
--- Statics belong to the player (vehicle menu): a stage may force them on, and afterwards they
--- return to how the player left them. Other lights are only managed while a stage is on.
local function SyncLight(vehicle, ELSvehicle, anyOn, isStatic, kind, id, on)
    local isOn, set
    if kind == 'extra' then
        isOn, set = IsVehicleExtraTurnedOn(vehicle, id), ToggleExtra
    else
        isOn, set = IsVehicleMiscTurnedOn(vehicle, id), ToggleMisc
    end
    -- the native may return true or 1 for "on", depending on the runtime
    isOn = isOn == true or isOn == 1
    local key = kind .. id

    if isStatic then
        if on then
            -- remember the player's setting the first time a stage takes over
            if ELSvehicle.forced[key] == nil then ELSvehicle.forced[key] = isOn end
            if not isOn then set(vehicle, id, true) end
        elseif ELSvehicle.forced[key] ~= nil then
            if isOn ~= ELSvehicle.forced[key] then set(vehicle, id, ELSvehicle.forced[key]) end
            ELSvehicle.forced[key] = nil
        end
    elseif anyOn and isOn ~= on then
        set(vehicle, id, on)
    end
end

--- @param number integer the light stage (1-10)
local function SetLightStage(vehicle, number, toggle)
    local ELSvehicle = kjEnabledVehicles[vehicle]
    local vcf = kjxmlData[GetCarHash(vehicle)]
    local stage = vcf.stages[number]

    -- reset all extras and miscs
    TriggerEvent('kjELS:resetExtras', vehicle)
    TriggerEvent('kjELS:resetMiscs', vehicle)

    -- set the light state
    ELSvehicle.stages[number] = toggle

    if stage.enableWarningBeep and toggle then
        -- a new token stops a loop from an earlier activation, so quick toggles never beep twice
        local token = {}
        ELSvehicle.beep[number] = token

        Citizen.CreateThread(function()
            -- this should be equal to the length of the audio file
            local period = math.floor((Config.WarningBeepDuration or 2.0) * 1000)

            while true do
                -- beep on the synced clock the patterns use, so it lines up with flashes of the same length
                Citizen.Wait(period - GetNetworkTimeAccurate() % period)

                if not (ELSvehicle.stages[number] and ELSvehicle.beep[number] == token and DoesEntityExist(vehicle)) then break end

                local volume = WarningBeepVolume(vehicle)
                if volume > 0 then
                    SendNUIMessage({ transactionType = 'playSound', transactionFile = 'WarningBeep', transactionVolume = volume })
                end
            end
        end)
    end
end

local function StaticsIncludesExtra(model, extra)
    return kjxmlData[model].statics.extras[extra] ~= nil
end

local function StaticsIncludesMisc(model, misc)
    return kjxmlData[model].statics.miscs[misc] ~= nil
end

RegisterNetEvent('kjELS:resetExtras')
AddEventHandler('kjELS:resetExtras', function(vehicle)
    if not vehicle or not DoesEntityExist(vehicle) then
        CancelEvent()
        return
    end

    local model = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))

    if not SetContains(kjxmlData, model) then
        CancelEvent()
        return
    end

    -- loop through all extra's
    for extra, info in pairs(kjxmlData[model].extras) do
        -- check if we can control this extra
        if info.enabled == true and not StaticsIncludesExtra(model, extra) then
            -- disable the extra (also disables auto repairs)
            ToggleExtra(vehicle, extra, false)
        end
    end
end)

RegisterNetEvent('kjELS:resetMiscs')
AddEventHandler('kjELS:resetMiscs', function(vehicle)
    if not vehicle or not DoesEntityExist(vehicle) then
        CancelEvent()
        return
    end

    local model = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))

    if not SetContains(kjxmlData, model) then
        CancelEvent()
        return
    end

    -- loop through all miscs
    for misc, info in pairs(kjxmlData[model].miscs) do
        -- check if we can control this misc
        if info.enabled == true and not StaticsIncludesMisc(model, misc) then
            -- disable the misc
            ToggleMisc(vehicle, misc, false)
        end
    end
end)

local function SetHorn(vehicle, ELSvehicle, status)
    ELSvehicle.horn = status

    -- stop the horn if it is honking
    if ELSvehicle.sound_id ~= nil then
        StopSound(ELSvehicle.sound_id)
        ReleaseSoundId(ELSvehicle.sound_id)

        ELSvehicle.sound_id = nil
    end

    if status then
        local mainHorn = kjxmlData[GetCarHash(vehicle)].sounds.mainHorn

        ELSvehicle.sound_id = GetSoundId()
        PlaySoundFromEntity(ELSvehicle.sound_id, mainHorn.audioString, vehicle, mainHorn.soundSet or 0, 0, 0)
    end
end

local function SetSiren(vehicle, ELSvehicle, status)
    ELSvehicle.siren = status

    -- stop the siren if it is playing
    if ELSvehicle.sound ~= nil then
        StopSound(ELSvehicle.sound)
        ReleaseSoundId(ELSvehicle.sound)

        ELSvehicle.sound = nil
    end

    local tone = kjxmlData[GetCarHash(vehicle)].sounds['srnTone' .. status]

    if tone then
        ELSvehicle.sound = GetSoundId()
        PlaySoundFromEntity(ELSvehicle.sound, tone.audioString, vehicle, tone.soundSet, 0, 0)
    end

    -- mute the native siren
    SetVehicleHasMutedSirens(vehicle, true)
end

--- Bring a vehicle in line with its synced 'els' state (see server/state.lua), changing only what differs
local function ApplyElsState(vehicle, state)
    if not kjxmlData or type(state) ~= 'table' or not DoesEntityExist(vehicle) or not IsELSVehicle(vehicle) then return end

    if kjEnabledVehicles[vehicle] == nil then AddVehicleToTable(vehicle) end

    local ELSvehicle = kjEnabledVehicles[vehicle]

    ELSvehicle.highBeamSwitch = state.highBeam

    local stages = type(state.stages) == 'table' and state.stages or {}
    for number in ipairs(kjxmlData[GetCarHash(vehicle)].stages) do
        local on = stages[number] == true
        if on ~= (ELSvehicle.stages[number] == true) then SetLightStage(vehicle, number, on) end
    end

    -- a horn with InterruptSiren silences the siren while it sounds (#179); the synced siren stays on
    local mainHorn = kjxmlData[GetCarHash(vehicle)].sounds.mainHorn
    local siren = state.siren or 0
    if state.horn == true and mainHorn and mainHorn.interruptSiren then siren = 0 end

    if siren ~= ELSvehicle.siren then SetSiren(vehicle, ELSvehicle, siren) end
    if (state.horn == true) ~= (ELSvehicle.horn == true) then SetHorn(vehicle, ELSvehicle, state.horn == true) end
end

-- instant updates for vehicles this client can see
AddStateBagChangeHandler('els', nil, function(bagName, _, value)
    local vehicle = GetEntityFromStateBagName(bagName)

    if vehicle ~= 0 then ApplyElsState(vehicle, value) end
end)

-- vehicles that come into range already have a state: pick it up
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)

        for _, vehicle in ipairs(GetGamePool('CVehicle')) do
            local state = Entity(vehicle).state.els

            if state then ApplyElsState(vehicle, state) end
        end
    end
end)

RegisterNetEvent('kjELS:updateIndicators')
AddEventHandler('kjELS:updateIndicators', function(dir, toggle)
    local vehicle = GetVehiclePedIsIn(PlayerPedId())

    -- disable all indicators first
    SetVehicleIndicatorLights(vehicle, 1, false) -- 1 is left
    SetVehicleIndicatorLights(vehicle, 0, false) -- 0 is right

    if dir == 'left' then
        SetVehicleIndicatorLights(vehicle, 1, toggle)
    elseif dir == 'right' then
        SetVehicleIndicatorLights(vehicle, 0, toggle)
    elseif dir == 'hazard' then
        SetVehicleIndicatorLights(vehicle, 1, toggle)
        SetVehicleIndicatorLights(vehicle, 0, toggle)
    end
end)

-- the light colour of real emergency LEDs, rather than pure RGB (pure blue looks purple on walls)
local ENV_COLORS = {
    BLUE = { 0, 70, 255 },
    RED = { 255, 10, 0 },
    GREEN = { 0, 255, 0 },
    WHITE = { 255, 255, 255 },
    AMBER = { 255, 130, 0 },
}

local modelBounds = {}

--- Where the reflection of a light starts, relative to the vehicle: the lamp's position from the VCF, or else its bone.
--- Some models hang their extras on bones far from the lamp, even below the road; a light there can't light the
--- ground, so the bone is kept within the vehicle's outline and at least 30 cm above its underside.
local function EnvLightPosition(vehicle, light, info)
    if info.env_at then return vector3(info.env_at.x, info.env_at.y, info.env_at.z) end

    local model = GetEntityModel(vehicle)
    if not modelBounds[model] then modelBounds[model] = { GetModelDimensions(model) } end
    local min, max = modelBounds[model][1], modelBounds[model][2]

    local bone = GetWorldPositionOfEntityBone(vehicle, GetEntityBoneIndexByName(vehicle, light.type .. '_' .. tostring(light.name)))
    local at = GetOffsetFromEntityGivenWorldCoords(vehicle, bone.x, bone.y, bone.z)
    local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end

    return vector3(
        clamp(at.x, min.x, max.x) + info.env_pos.x,
        clamp(at.y, min.y, max.y) + info.env_pos.y,
        clamp(at.z, math.min(min.z + 0.3, max.z), max.z) + info.env_pos.z
    )
end

local function CreateEnviromentLight(vehicle, light, info)
    -- everything is relative to the vehicle, so it turns with it
    local at = EnvLightPosition(vehicle, light, info)
    local direction = info.env_dir
    if info.env_rotate then
        -- a rotating beacon on the synced clock, clockwise seen from above, starting at the front
        local turn = 60000 / info.env_rotate_rpm
        local angle = (GetNetworkTimeAccurate() % turn) / turn * 2 * math.pi
        direction = { x = math.sin(angle), y = math.cos(angle) }

        -- RotateWith="siren19": follow the reflector the game turns (carcols.meta), so the beam matches the lamp
        -- (GetEntityBoneObjectRotation doesn't exist on every game build: the world rotation minus the vehicle's heading instead)
        local bone = info.env_rotate_with and GetEntityBoneIndexByName(vehicle, info.env_rotate_with) or -1
        if bone ~= -1 and GetEntityBoneRotation then
            local yaw = math.rad(GetEntityBoneRotation(vehicle, bone).z - GetEntityHeading(vehicle))
            direction = { x = -math.sin(yaw), y = math.cos(yaw) }
        end
    end
    -- start a cone 30 cm out from the lamp, so it doesn't flood the vehicle's own roof or bumper at point-blank range
    if direction then at = at + vector3(direction.x * 0.3, direction.y * 0.3, 0.0) end
    local position = GetOffsetFromEntityInWorldCoords(vehicle, at.x, at.y, at.z)
    local origin = GetEntityCoords(vehicle)

    local rgb = ENV_COLORS[info.env_color] or ENV_COLORS.RED
    local range = Config.EnvironmentalLights.Range or 50.0
    local intensity = Config.EnvironmentalLights.Intensity or 1.0
    -- undocumented, behaves like a falloff curve: higher fades out before the edge of the range (tested: 1 = hard edge, 5 = softer)
    local shadow = 12.0

    if direction then
        -- a cone in the direction the light faces, tilted a little down onto the road
        local dir = GetOffsetFromEntityInWorldCoords(vehicle, direction.x, direction.y, -0.15) - origin

        -- roundness 1.0 = smooth edge; shortcut: cone width, brightness and edge are eyeballed defaults, make them configurable if VCFs need different ones
        DrawSpotLight(
            position.x, position.y, position.z,
            dir.x, dir.y, dir.z,
            rgb[1], rgb[2], rgb[3],
            -- falloff 4: an even spread; 15 put most light on the car itself and cut off a few metres out
            range, intensity * 0.25, 1.0, 70.0, 4.0
        )
        return
    end

    -- draw the light all around
    DrawLightWithRangeAndShadow(
        position.x, position.y, position.z,
        rgb[1], rgb[2], rgb[3],
        range, intensity, shadow
    )
end

Citizen.CreateThread(function()
    while true do
        -- wait for VCF data to load
        while not kjxmlData do Citizen.Wait(0) end

        -- synced across all clients, so everyone sees the same flash (#41)
        local now = GetNetworkTimeAccurate()

        for vehicle, ELSvehicle in pairs(kjEnabledVehicles) do
            local data = DoesEntityExist(vehicle) and kjxmlData[GetCarHash(vehicle)]

            if data then
                local anyOn = Pattern.anyStageOn(ELSvehicle.stages)
                local extras, miscs = {}, {}

                if anyOn then
                    -- keep the engine on whilst the lights are activated
                    SetVehicleEngineOn(vehicle, true, true, false)

                    extras, miscs = Pattern.litLights(data, ELSvehicle.stages, now)
                end

                -- GTA's own 'emergency mode' (AI traffic pulls over) while an emergency stage is on; a short press
                -- on the horn key switches it off in the game, so it is put back every frame (#30)
                local emergency = Pattern.emergencyOn(data, ELSvehicle.stages)
                local sirenOn = IsVehicleSirenOn(vehicle)
                if (sirenOn == true or sirenOn == 1) ~= emergency then
                    SetVehicleHasMutedSirens(vehicle, true)
                    SetVehicleSiren(vehicle, emergency)
                end

                data.patternLights = data.patternLights or Pattern.lightsUsed(data)

                -- compare with what is actually on: the owner's synced extras arrive a few frames
                -- late on other clients and would otherwise linger (both sides lit at once)
                for extra in pairs(data.patternLights.extras) do
                    SyncLight(vehicle, ELSvehicle, anyOn, data.statics.extras[extra] ~= nil, 'extra', extra, extras[extra] == true)
                end
                for misc in pairs(data.patternLights.miscs) do
                    SyncLight(vehicle, ELSvehicle, anyOn, data.statics.miscs[misc] ~= nil, 'misc', misc, miscs[misc] == true)
                end

                -- flashing high beams, on the same clock as the patterns (#185)
                -- known limit: the game ignores this full beam for the driver's own view while their headlight
                -- switch is off (tested every SetVehicleLights mode); all other players do see it

                -- nil: not flashing (no stage on, or the menu switch / the VCF says no)
                local highBeam = Pattern.highBeamOn(data, ELSvehicle.stages, now, ELSvehicle.highBeamSwitch)

                if highBeam ~= nil then
                    if not ELSvehicle.highBeam then
                        -- remember the lights to restore them later (booleans, or 0/1 on older runtimes)
                        local _, lightsOn, highbeamsOn = GetVehicleLightsState(vehicle)
                        ELSvehicle.highBeam = {
                            lightsOn = lightsOn == true or lightsOn == 1,
                            highbeamsOn = highbeamsOn == true or highbeamsOn == 1,
                        }

                        -- keep headlights that were off on for the whole stage, so the tail lights don't flash
                        if not ELSvehicle.highBeam.lightsOn then SetVehicleLights(vehicle, 2) end
                    end

                    SetVehicleFullbeam(vehicle, highBeam)
                    SetVehicleLightMultiplier(vehicle, highBeam and (Config.HighBeamIntensity or 5.0) or 1.0)
                elseif ELSvehicle.highBeam then
                    -- stopped flashing: restore the lights as they were
                    SetVehicleFullbeam(vehicle, ELSvehicle.highBeam.highbeamsOn)
                    SetVehicleLightMultiplier(vehicle, 1.0)
                    if not ELSvehicle.highBeam.lightsOn then SetVehicleLights(vehicle, 0) end

                    ELSvehicle.highBeam = nil
                end

                for extra, info in pairs(data.extras) do
                    -- the native returns 0 for off, which is truthy in Lua: the reflection would never go out
                    local extraOn = IsVehicleExtraTurnedOn(vehicle, extra)
                    if (extraOn == true or extraOn == 1) and info.env_light then
                        local light = {
                            type = 'extra',
                            name = extra
                        }

                        -- flash on walls
                        CreateEnviromentLight(vehicle, light, info)
                    end
                end

                for misc, info in pairs(data.miscs) do
                    if IsVehicleMiscTurnedOn(vehicle, misc) and info.env_light then
                        local light = {
                            type = 'misc',
                            name = ConvertMiscIdToName(misc)
                        }

                        -- flash on walls
                        CreateEnviromentLight(vehicle, light, info)
                    end
                end
            end
        end

        Citizen.Wait(0)
    end
end)

--- Stop a sound if it is playing and release its ID
local function ReleaseSound(soundId)
    if soundId == nil then return end

    StopSound(soundId)
    ReleaseSoundId(soundId)
end

-- clean up vehicles that were deleted, despawned or went out of range (#188, #140)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)

        for vehicle, ELSvehicle in pairs(kjEnabledVehicles) do
            if not DoesEntityExist(vehicle) then
                -- stop all light stage threads
                ELSvehicle.stages = {}

                -- stop the siren and horn
                ReleaseSound(ELSvehicle.sound)
                ReleaseSound(ELSvehicle.sound_id)

                kjEnabledVehicles[vehicle] = nil
            end
        end
    end
end)
