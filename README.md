# Room Thermostat

On/off room heating model built in MATLAB/Simulink: a relay with 1 °C hysteresis switches a heater between 20 and 0 to hold a room at a 22 °C setpoint while the outside stays at 10 °C.

![Relay thermostat block diagram](room-thermostat-block-diagram.png)

## Overview

- **Plant:** single heat balance integrated over time, room starts at 15 °C
- **Controller:** Relay with ±1 °C hysteresis, heater output 20 when on and 0 when off
- **Disturbance:** fixed outside temperature of 10 °C, which the room loses heat to
- **Setpoint:** 22 °C
- **Simulation:** 120 s with Simulink's default variable-step solver

This is the classic on/off alternative to a continuous controller: no tuning gains, just a switching band, and the room settles into a steady limit cycle inside that band instead of a constant value.

## Model structure

| Block | Type | Role |
| --- | --- | --- |
| `Setpoint` | Constant | Target room temperature, 22 |
| `Error` | Sum (+-) | Setpoint minus room temperature |
| `Heater` | Relay | On when the error rises above +1, off when it falls below -1; outputs 20 or 0 |
| `Outside` | Constant | Outside temperature, 10 |
| `HeatBalance` | Sum (++-) | Heater output plus outside temperature minus room temperature |
| `Gain` | Gain | Scales the net heat, 0.05 |
| `Integrator` | Integrator | Turns the scaled heat balance into room temperature, initial condition 15 |
| `Scope` | Scope | Live trace during the simulation |

Signal path: `Setpoint -> Error -> Heater -> HeatBalance -> Gain -> Integrator -> Scope`, with the room temperature fed back into `Error` and subtracted again at `HeatBalance`.

Sign convention: the setpoint enters the `Error` block's + port and the room temperature its - port, so the error is setpoint minus room temperature. The room temperature is subtracted at `HeatBalance`, so a warmer room reduces the net heat and the loop is negative feedback.

## Parameters

| Parameter | Value |
| --- | --- |
| Setpoint | 22 °C |
| Outside temperature | 10 °C |
| Initial room temperature | 15 °C |
| Relay hysteresis | ±1 °C (on above 23, off below 21 in room terms) |
| Heater output | 20 when on, 0 when off |
| Heat-balance gain | 0.05 |
| Stop time | 120 s |
| Solver | variable-step (Simulink default) |

## Results

![Relay thermostat response](room-thermostat-response.png)

*Closed-loop response reproduced from the model's own parameters and relay settings. It is a re-plot of the simulated behaviour, not a screenshot taken inside MATLAB.*

The room heats from 15 °C with the heater on continuously, enters the 21-23 °C band at about t = 17 s, and then cycles between 21 and 23 °C with a period of roughly 6 s as the relay switches the heater on and off.

## Files

| File | Description |
| --- | --- |
| `room_thermostat.slx` | Simulink model |
| `build_room_thermostat.m` | Script that rebuilds the model, saves it and runs the simulation |
| `room-thermostat-block-diagram.png` | Block diagram of the model |
| `room-thermostat-response.png` | Response figure |

GitHub cannot preview Simulink files, which is why the block diagram is included as an image.

## How to run

Requires MATLAB with Simulink (base Simulink only, no extra toolboxes).

**Option 1, open the model:** open `room_thermostat.slx` in Simulink and press Run. The trace appears in `Scope`.

**Option 2, rebuild from script:** put the folder on the MATLAB path and run `build_room_thermostat.m`. The script creates the model from scratch, saves it, opens the scope and simulates for 120 s. Note that it overwrites `room_thermostat.slx`.

The model logs to the Scope only, with no To Workspace block, so the response figure above comes from re-plotting the same model equations rather than from a logged MATLAB variable.
