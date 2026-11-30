Config = {}

-- Audio banks for custom sirens, e.g. WM Server Sirens (uncomment below) or one made with SirenSharp
-- See https://github.com/Walsheyy/WMServerSirens and https://github.com/BJDubb/SirenSharp
Config.AudioBanks = {
    -- 'DLC_WMSIRENS\\SIRENPACK_ONE',
}

-- VCF files are found automatically in the xmlFiles folder.
-- If your host blocks that (you'll see an error in the server console), list them here instead:
-- Config.VCFFiles = {
--     'police.xml',
--     'ambulance.xml',
-- }

-- Change these values to tweak the light reflections around your vehicle
Config.EnvironmentalLights = {
    Range = 20.0, -- how far the light reaches (metres)
    Intensity = 0.25, -- how intense the light source is
}

-- You can make the flashing high beams brighter. Set to 1.0 for GTA default
Config.HighBeamIntensity = 5.0

-- Whether vehicle passengers are allowed to control the lights and sirens
Config.AllowPassengers = false

-- Whether you can toggle the siren, even when the lights are out
Config.SirenAlwaysAllowed = false

-- Whether vehicle indicator control should be enabled
Config.Indicators = true

-- Enables a short honk when a siren is activated
Config.HornBlip = true

-- Enables a short beep when a light stage or siren is activated
Config.Beeps = false

-- Duration for the warning beep (in seconds)
-- Should be equal to the WarningBeep.ogg file
-- Only change this if you replace the audio file with your own
Config.WarningBeepDuration = 2.0

-- Who hears the warning beep: 0.0 = only people in the vehicle,
-- otherwise people outside hear it too, fading out over this many meters
Config.WarningBeepRange = 0.0

-- Enables controller support for controlling the primary light stage and the sirens
-- DPAD_LEFT = toggle primary lights
-- DPAD_DOWN = toggle siren 1
-- B = activate next siren
Config.ControllerSupport = true

-- Customize various strings to your own liking
Config.Translations = {
    VehicleControlMenu = {
        MenuTitle = 'Vehicle Control Menu',
        ExtraDoesNotExist = 'This extra does not exist on your vehicle!',
        MiscDoesNotExist = 'This misc does not exist on your vehicle!',
        FlashingHighBeam = 'Flashing high beam',
    }
}
