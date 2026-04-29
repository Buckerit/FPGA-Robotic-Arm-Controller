# Robotic Arm Controller

## Overview

This project implements a robotic arm controller on an FPGA using formal finite state machine design. The system controls X/Y movement, arm extension/retraction, and a grappler claw.

The design is built around three interacting state machines:

- `SM` — X/Y motion controller
- `SM1` — extender controller
- `SM2` — grappler controller

All state machines use a shared global clock and clock enable, and follow the required FSM structure:

- Register section: sequential logic only
- Transition section: combinational logic only
- Decoder section: output logic only

## Features

- Captures X/Y target coordinates from switches
- Moves X and Y independently toward target positions
- Extends and retracts the robotic arm using a bidirectional shift register
- Toggles the grappler open/closed only when the extender is fully extended
- Blocks motion when the extender is out
- Displays extender position and system status on LEDs
- Uses synchronized push-button inputs

## Hardware Controls

### Inputs

| Signal | Function |
|---|---|
| `pb_n[3]` | Reset |
| `pb_n[2]` | Motion control |
| `pb_n[1]` | Extender control |
| `pb_n[0]` | Grappler control |
| `sw[7:4]` | X target position |
| `sw[3:0]` | Y target position |

### Outputs

| Signal | Function |
|---|---|
| `leds[5:2]` | Extender position |
| `leds[1]` | Grappler status, `1 = closed`, `0 = open` |
| `leds[0]` | Motion error status |
| `seg7_data` | X/Y position display data |
| `seg7_char1`, `seg7_char2` | Seven-segment digit selectors |

## State Machines

### X/Y Motion Controller (`SM`)

The X/Y controller captures switch values as target coordinates and moves the current X/Y position toward those targets.

Behavior:
- Pressing the motion button captures the current switch values.
- Releasing the button starts motion.
- X and Y move together when both axes need movement.
- If one axis reaches its target first, the other axis continues moving alone.
- If the extender is out, motion is blocked and an error signal is raised.

### Extender Controller (`SM1`)

The extender controller manages arm extension and retraction.

It uses six states:
- fully retracted
- button pressed, waiting for release to extend
- extending
- fully extended
- button pressed, waiting for release to retract
- retracting

The extender position is stored in a 4-bit bidirectional shift register:
- `0000` = fully retracted
- `1111` = fully extended

The extender also generates `grappler_enbl`, which allows the grappler to operate only when the arm is fully extended.

### Grappler Controller (`SM2`)

The grappler controller toggles the claw open and closed.

It uses four states:
- open
- button pressed, waiting for release to close
- closed
- button pressed, waiting for release to open

The grappler only responds when `grappler_enbl` is active. This prevents the claw from changing state unless the extender is fully extended.

## Design Notes

This project follows formal FSM design rules from the lab manual:

- All FSMs use synchronous state updates.
- State registers update only on the global clock.
- State transitions are gated by the global clock enable.
- Outputs are not assigned in the register or transition sections.
- Button press and button release actions are handled in separate states.
- Default assignments are used in combinational logic to avoid latch inference.

## Error Handling

The controller raises a motion error when motion is requested while the extender is not fully retracted. In this state:

- X/Y movement is disabled.
- `posc_err` is asserted.
- The extender remains enabled so the arm can be retracted.
- Normal motion can resume after the extender is retracted.

## Files

| File | Description |
|---|---|
| `LogicalStep_Lab4_top.v` | Top-level module connecting infrastructure, controllers, counters, registers, and outputs |
| `SM.v` | X/Y motion controller FSM |
| `SM1.v` | Extender controller FSM |
| `SM2.v` | Grappler controller FSM |
| `Bidir_shift_reg.v` | 4-bit bidirectional shift register for extender position |
| `REG_4bit.v` | 4-bit target capture register |
| `U_D_Bin_Counter4bit.v` | 4-bit up/down counter for X/Y position |
| `Compx4.v` | 4-bit comparator |
| `SevenSegment.v` | Seven-segment decoder |

## Build Instructions

1. Open the Quartus project.
2. Set `LogicalStep_Lab4_top` as the top-level module.
3. Compile the project.
4. Generate the `.sof` file.
5. Program the FPGA.
6. Use the push buttons and switches to test motion, extension, and grappler behavior.

## Project Summary

This lab demonstrates synchronous digital system design using multiple interacting finite state machines. The final controller coordinates motion, extension, and grappler behavior while enforcing safety constraints through enable signals and error handling.
