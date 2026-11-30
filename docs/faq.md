# Frequently Asked Questions

## 1. Why don't other cars pull over?

The game has to treat the vehicle as an emergency vehicle:

- its `vehicles.meta` entry needs the flag `FLAG_EMERGENCY_SERVICE` or `FLAG_LAW_ENFORCEMENT`;
- its `carvariations.meta` entry needs a `sirenSettings` value (see [#2](#2-why-are-my-tail-lights-or-other-lights-flashing)).

MISS-ELS then switches the game's emergency mode on while a light stage with `IsEmergency` (the default) is on, and traffic moves over.

## 2. Why are my tail lights (or other lights) flashing?

`sirenSettings` points to siren settings in a `carcols.meta`, and those can flash lights of their own, like the tail lights. MISS-ELS switches the game's siren on during an emergency stage, so they flash along. Point `sirenSettings` to settings that don't, for example `9`:

```xml
<Item>
    <modelName>police</modelName>
    <!-- colors, kits, ... -->
    <sirenSettings value="9" />
</Item>
```

Load the `carvariations.meta` from your vehicle resource's `fxmanifest.lua`:

```lua
files {
    'carvariations.meta',
}

data_file 'VEHICLE_VARIATION_FILE' 'carvariations.meta'
```

## 3. My vehicle has no ELS. What's wrong?

- The VCF must be named after the vehicle's spawn name, e.g. `police3.xml`, and be in the `xmlFiles` folder. See [Adding VCF files](adding_vcfs.md).
- Restart MISS-ELS after adding or changing a VCF.
- Look at the server console: MISS-ELS reports VCFs it can't read and mistakes in them.

## 4. The reflections are in the wrong place, or too bright

- Some models attach their lights far from where they are drawn. Set `PositionX`, `PositionY` and `PositionZ` on the light to where the lamp is, and `Direction` for lights that face one way. See [the VCF reference](vcf.md#extras-and-miscs-eoverride).
- `Config.EnvironmentalLights` sets how far and how bright the reflections are. The values of MISS-ELS 2 (`Range = 80.0`, `Intensity = 1.0`) are much too bright for version 3; the defaults are `20.0` and `0.25`.

## 5. How do players use light stages 4 to 10?

They have no default keys. Each player binds them in *Settings → Key Bindings → FiveM*, at "Toggle light stage 4" and so on.
