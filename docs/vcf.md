# Vehicle Configuration File (VCF)

A Vehicle Configuration File, shortly VCF, is an XML file which contains all ELS-related configuration for a specific vehicle. Each ELS-enabled vehicle must have its own configuration file set up in order for ELS to know how to handle it.

A VCF consists of 4 main sections:

- extras and miscs (`EOVERRIDE`)
- statics (`STATIC`)
- sounds (`SOUNDS`)
- light stages (`STAGES`), or the 2.x `PATTERN` section

All four sections must be present, otherwise the file won't be valid. They live under the main `<vcfroot>` tag. You can use the bare configuration file below to start completely from scratch, or edit one of the configuration examples included in the `xmlFiles` directory.

Alternatively, you can use [this convenient graphical interface](https://matsn0w.github.io/MISS-ELS)! It still writes the 2.x `PATTERN` format, which MISS-ELS 3 reads just fine.

```xml
<?xml version="1.0" encoding="utf-8"?>
<!-- ELS VEHICLE CONFIGURATION FILE -->
<vcfroot Description="Bare bone configuration file" Author="matsn0w" Version="1.1.0">
    <!-- LIGHTS CONFIGURATION -->
    <EOVERRIDE></EOVERRIDE>

    <!-- STATIC EXTRAS -->
    <STATIC></STATIC>

    <!-- SOUNDS & SIREN CONFIG -->
    <SOUNDS>
        <MainHorn />
        <SrnTone1 />
        <SrnTone2 />
        <SrnTone3 />
        <SrnTone4 />
    </SOUNDS>

    <!-- LIGHT STAGES -->
    <STAGES>
        <Stage Number="1" Name="Primary"></Stage>
    </STAGES>
</vcfroot>
```

## Extras and miscs: `EOVERRIDE`

This section defines the configuration of the extras and miscs that live on the vehicle.

These parts are a bit like vehicle modifications (you can often change the look of the wheels for example), but with the difference that they can be enabled or disabled. This means that you can choose whether you want to see it on the vehicle. Normally, these parts are used for optional features like the cupholders in the Blista. A clever guy once came up with the idea of using these to create more dynamic light bars on emergency vehicles. This gives the player much more options and flexibility compared to the native lightbars. Now, advanced configurations with fancy traffic advisors and takedown lights are possible. Nice!

The only limitation is the amount of extras and miscs that can be placed on a vehicle. The game developers limited this to 12 extras (numbered from 1 to 12) and 26 miscs (a-z). This means you can have a maximum of 38 different lights on your vehicle. You can, if you want, combine multiple light sources into one extra or misc. The configuration depends on the vehicle and needs to be set up correctly by it's the author. **This means that every car is unique, and so is the corresponding VCF!**

Using miscs as light source is a little more advanced feature, read more about it [here](miscs.md).

In the `EOVERRIDE` section, you can define the extras and miscs on your vehicle and configure some options for each of them. Consult the author of the vehicle if you are unsure about the layout of the vehicle.

As you can see in the example below, you should define each extra as `ExtraXX` where XX is the ID of the extra. ID's lower than 10 must have a leading 0. Most options are optional and will fall back to a default value when not specified. You can omit an option, but it's totally OK to specify them anyway. See the configuration table for an explanation of each option. Miscs are defined as `MiscX` where X is any letter of the alphabet.

You should only define extras and miscs that are controlled by MISS-ELS. MISS-ELS won't touch any others.

Example configuration:

```xml
<EOVERRIDE>
    <Extra01 AllowEnvLight="true" Color="blue" />
    <Extra02 AllowEnvLight="true" Color="blue" />
    <Extra03 AllowEnvLight="true" Color="blue" />
    <Extra04 AllowEnvLight="true" Color="blue" />
    <Extra07 AllowEnvLight="true" Color="red" />
    <Extra08 AllowEnvLight="true" Color="red" />
    <Extra09 AllowEnvLight="true" Color="red" OffsetX="0.40" OffsetY="-0.80" OffsetZ="0.40" />
    <Extra10 AllowEnvLight="true" Color="blue" Direction="front" />
    <Extra11 AllowEnvLight="false" />
    <Extra12 />
</EOVERRIDE>
```

Options:

| Name                      | Type    | Values                                   | Default | Description                                                                                                                                                               |
| ------------------------- | ------- | ---------------------------------------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| AllowEnvLight             | boolean | `true`, `false`                          | `false` | Whether environment lights are enabled or not. This is better known as 'flashing on the walls'.                                                                           |
| Color                     | string  | `red`, `green`, `blue`, `white`, `amber` | `red`   | Specifies the color of environment lights (reflections). Should be set when AllowEnvLight is set to true.                                                                 |
| OffsetX, OffsetY, OffsetZ | float   | a positive or negative decimal number    | `0.0`   | Optionally specifies an offset for the environment light on the x, y or z-axis, relative to the origin of the light source and the vehicle (x is right, y is forward, z is up). This will 'move' the reflection of the light. |
| Direction                 | string  | `front`, `rear`, `left`, `right`, `rotate` | -     | Optionally makes the reflection shine in one direction, relative to the vehicle, instead of all around. Use it for lights that face one way, like grille lights or the sides of a rotating beacon. `rotate` turns the reflection around, for a rotating beacon that is a single light. |
| PositionX, PositionY, PositionZ | float | a positive or negative decimal number | - | Optionally specifies where the lamp is, in metres from the centre of the vehicle (x is right, y is forward, z is up). The reflection starts there instead of at the extra or misc on the model. Use it when the reflection appears in the wrong place: some models attach their lights far from where they are drawn. Without it, MISS-ELS keeps the reflection within the vehicle's outline. |
| RotateWith                | string  | a bone name, like `siren19`              | -       | Optionally makes a `rotate` reflection follow a bone the game turns, so the beam points where the reflector in the light points. This also needs a change in `carcols.meta`, see [Rotating beacons](#rotating-beacons). |
| RotationSpeed             | float   | turns per minute, above 0                | `140`   | Optionally sets how fast a `rotate` reflection turns. Not used with `RotateWith`: the game sets the speed there. |

### Rotating beacons

A rotating beacon can be one light whose reflection turns around: give it `Direction="rotate"` and, if you like, a `RotationSpeed`. MISS-ELS turns the reflection; nothing else is needed.

Some models have a reflector inside the beacon that the game can turn, on a siren bone (`siren1` to `siren20`). To make the reflection turn with it:

1. In the vehicle's `carcols.meta`, in its siren settings, set `rotate` to `true` for that siren and give its `rotation` a `speed` and a `sequencer` that is always on (`4294967295`). Set `light` to `false`, so the game draws no light of its own next to the reflection of MISS-ELS.
2. In the vehicle's `carvariations.meta`, point `sirenSettings` to the `id` of those siren settings.
3. In the VCF, give the beacon's light `Direction="rotate" RotateWith="siren19"` (the bone of the reflector), and keep the light on during the stage, e.g. `<Stage Number="1" Extras="1" />`.

The game turns the reflector while an emergency stage is on (MISS-ELS switches the game's siren on for it), and the reflection follows the reflector, for every player. Restart the server after changing the `.meta` files: players load them when they connect.

```xml
<Item> <!-- siren19 in carcols.meta -->
    <rotation>
        <delta value="0.00000000" />
        <start value="0.00000000" />
        <speed value="1.00000000" />
        <sequencer value="4294967295" />
        <multiples value="1" />
        <direction value="false" />
        <syncToBpm value="true" />
    </rotation>
    <!-- flashiness, corona, color, intensity, ... -->
    <rotate value="true" />
    <flash value="false" />
    <light value="false" />
</Item>
```

## Static extras and miscs: `STATIC`

This section allows you to specify which extras and/or miscs on your vehicle are static. All statics defined here are enabled in a special menu (`U` key by default). In this menu, you can quickly enable or disable the static. You can also define a custom name to easily identify it. This will be visible in the menu.

If you do not specify a `Name`, the menu will display it as 'Extra XX' (where XX is the ID of the extra) or 'Misc X' (where X is the ID of the misc).

Note that you must still configure the extra/misc in the `EOVERRIDE` section.

Example:

```xml
<STATIC>
    <Extra11 Name="Bullbar" />
    <Extra12 Name="Takedown lights" />
    <MiscK Name="Cup of coffee" />
</STATIC>
```

Options:

| Name | Type   | Values            | Default                | Description                           |
| ---- | ------ | ----------------- | ---------------------- | ------------------------------------- |
| Name | string | any name you like | `Extra XX` or `Misc X` | A human readable name for the static. |

## Sounds: `SOUNDS`

This section defines the sound for each siren on your vehicle. You can enable up to 4 different sirens for each vehicle. Also, you can optionally set a custom horn sound for the vehicle. This can be used to enable an airhorn for example. The `NineMode` setting from 2.x was removed in v3; it is ignored if your VCF still has it.

If you are using custom sirens, such as [WMServerSirens](https://github.com/Walsheyy/WMServerSirens) or [SirenSharp](https://github.com/BJDubb/SirenSharp), you can specify the sound set too. ELS will use the game's native sound effects otherwise. Make sure to include the sound set under `Config.AudioBanks` in order for it to load.

Now, you might ask yourself: how do I know which sounds I can use? Well... it's complicated. There doesn't seem to be an unequivocal answer to that question. You can read [this forum topic](gtaforums.com/topic/795622-audio-for-mods), especially [this comment](https://gtaforums.com/topic/795622-audio-for-mods/?do=findComment&comment=1068658778) for some guidelines.

_Note that you can use WMServerSirens and native game sounds mixed together (do not specify a SoundSet to use a native game sound)._

Example with WMServerSirens:

```xml
<SOUNDS>
    <MainHorn AllowUse="false" />
    <SrnTone1 AllowUse="true" AudioString="SIREN_ALPHA" SoundSet="DLC_WMSIRENS_SOUNDSET" />
    <SrnTone2 AllowUse="true" AudioString="SIREN_BRAVO" SoundSet="DLC_WMSIRENS_SOUNDSET" />
    <SrnTone3 AllowUse="true" AudioString="VEHICLES_HORNS_SIREN_1" />
    <SrnTone4 AllowUse="false" />
</SOUNDS>
```

Example with native game sounds:

```xml
<SOUNDS>
    <MainHorn AllowUse="true" AudioString="SIRENS_AIRHORN" />
    <SrnTone1 AllowUse="true" AudioString="VEHICLES_HORNS_SIREN_1" />
    <SrnTone2 AllowUse="true" AudioString="VEHICLES_HORNS_SIREN_2" />
    <SrnTone3 AllowUse="true" AudioString="VEHICLES_HORNS_POLICE_WARNING" />
    <SrnTone4 AllowUse="true" AudioString="VEHICLES_HORNS_AMBULANCE_WARNING" />
</SOUNDS>
```

Options:

**MainHorn**:
| Name | Type | Values | Default | Description |
| ----------- | ------- | ------------------------- | ---------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| AllowUse | boolean | `true`, `false` | `false` | Whether the custom horn is enabled or not. The game's horn for the vehicle will be used (different depending on the `vehicles.meta` entry for it). |
| AudioString | string | name hash of sound to use | `SIRENS_AIRHORN` | The name of an audio to play. Must be compatible with the [`PLAY_SOUND_FROM_ENTITY`](https://docs.fivem.net/natives/?_0xE65F427EB70AB1ED) native. |
| SoundSet | string | name of sound bank to use | - | The name of the sound set if using WMServerSirens. |
| InterruptSiren | boolean | `true`, `false` | `false` | Whether the horn silences the siren while it sounds, like an air horn in some countries. |

**SrnTone1-4**:

| Name        | Type    | Values                    | Default | Description                                                                                                                                       |
| ----------- | ------- | ------------------------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| AllowUse    | boolean | `true`, `false`           | `false` | Whether the siren is enabled or not.                                                                                                              |
| AudioString | string  | name hash of sound to use | -       | The name of an audio to play. Must be compatible with the [`PLAY_SOUND_FROM_ENTITY`](https://docs.fivem.net/natives/?_0xE65F427EB70AB1ED) native. |
| SoundSet    | string  | name of sound bank to use | -       | The name of the sound set if using WMServerSirens.                                                                                                |

## Patterns: `PATTERN`

This section explains how to create a nice lighting pattern for the vehicle. There are three light stages that you can use: primary, secondary and 'rear reds' (also known as 'warning'). Each pattern goes into it's own section as you can see in the example below.

Each pattern consists of one or more 'flashes'. For each flash, you can define how long it will be active and which extras light up. You can specify more than one extra per flash. Omitting or leaving the Extras key empty will be handled as 'waiting time'.

The duration is measured in milliseconds. Flashes will be executed by appearance order and the entire pattern will be looped. Separate multiple extras with a comma.

It's recommended to include an 'empty flash' at the bottom of each pattern to make the transition from last to first flash smooth.

### Extra options

You can optionally set `IsEmergency` to `false` if you don't want vehicles to pull over when you have that light stage activated. The siren only works while a stage with `IsEmergency` is on.

Also, you can set `FlashHighBeam` to `true` if you want your head lights to flash every .5 seconds. This is disabled by default. You can tweak the flash intensity in `config.lua`. By default, the intensity is set to `5.0`. The game default is `1.0`. Players can override this per vehicle with the flashing high beams switch in the vehicle menu (U).

Finally, you can toggle `EnableWarningBeep` to `true` to add a subtile warning beep sound to indicate that, for example, your stop sign is turned on. By default, this is `false`. You can tweak the length of the beep by editing `Config.WarningBeepDuration`. The length of the default sound is 2 seconds. If you replace the audio file, make sure to set the duration to the exact length of the beep (or even longer to add a delay). Only people in the vehicle hear the beep, unless you set `Config.WarningBeepRange`. The beep runs on the same clock as the flashes: give the flashes the same length as the beep (2000 ms by default) and the beep sounds every time the lights switch.

Pattern example:

```xml
<PATTERN>
    <PRIMARY IsEmergency="true" FlashHighBeam="true" EnableWarningBeep="true">
        <Flash Duration="50" Extras="1,4" />
        <Flash Duration="50" />
        <Flash Duration="150" Extras="1,4" />
        <Flash Duration="50" />
        <Flash Duration="50" Extras="2,3" />
        <Flash Duration="50" />
        <Flash Duration="150" Extras="2,3" />
        <Flash Duration="50" />
    </PRIMARY>

    <SECONDARY>
        <Flash Duration="50" Extras="5" />
        <Flash Duration="50" Extras="" />
        <Flash Duration="150" Extras="5" />
        <Flash Duration="50" Extras="" />
        <Flash Duration="50" Extras="6" />
        <Flash Duration="50" Extras="" />
        <Flash Duration="150" Extras="6" />
        <Flash Duration="50" Extras="" />
    </SECONDARY>

    <REARREDS IsEmergency="false" FlashHighBeam="false" EnableWarningBeep="false">
        <Flash Duration="1000" Extras="8" />
        <Flash Duration="250" />
        <Flash Duration="1000" Extras="7" />
        <Flash Duration="250" />
    </REARREDS>
</PATTERN>
```

The `PATTERN` format keeps working in v3: `PRIMARY` is light stage 1 (Q), `REARREDS` stage 2 (K) and `SECONDARY` stage 3 (L). For more stages, patterns that run at the same time or lights that stay on, use `STAGES` instead.

## Light stages: `STAGES` (v3)

`STAGES` replaces `PATTERN` (use one of the two, not both). You can define up to 10 light stages. Stages 1 to 3 are on Q, K and L; players can bind stages 4 to 10 themselves in the FiveM key settings (*Settings → Key Bindings → FiveM*). The siren works while a stage with `IsEmergency="true"` (the default) is on, and stops when the last one goes off.

Each `Stage` has:

- `Number` (required): 1 to 10.
- `Name`: shown in messages, e.g. `Front`.
- `IsEmergency`, `FlashHighBeam` and `EnableWarningBeep`: the same options as in `PATTERN` (see above).
- `Extras` and `Miscs`: lights that stay on for as long as the stage is on, e.g. a control panel or a takedown light.
- One or more `Pattern` elements with `Flash` elements, as in `PATTERN`. All patterns of a stage run at the same time, so the front and the rear of a vehicle can each have their own rhythm, on one key.

```xml
<STAGES>
    <Stage Number="1" Name="Front" FlashHighBeam="true" Extras="11">
        <Pattern>
            <Flash Duration="100" Extras="1" />
            <Flash Duration="100" />
            <Flash Duration="100" Extras="4" />
            <Flash Duration="100" />
        </Pattern>
        <Pattern>
            <Flash Duration="700" Extras="5" />
            <Flash Duration="700" Extras="6" />
        </Pattern>
    </Stage>

    <Stage Number="2" Name="Rear reds" IsEmergency="false" EnableWarningBeep="true">
        <Pattern>
            <Flash Duration="1000" Extras="7" />
            <Flash Duration="1000" Extras="8" />
        </Pattern>
    </Stage>

    <Stage Number="4" Name="Scene lights" IsEmergency="false" Extras="9,10" />
</STAGES>
```
