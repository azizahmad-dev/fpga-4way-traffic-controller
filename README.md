# FPGA 4-Way Traffic Light Controller (10-LED Optimized)

Verilog-2001 Moore FSM for a 4-way intersection, targeting the Digilent Nexys 3
(Spartan-6) with Xilinx ISE.

## Background
This started as a Digital Logic Design lab project (EE-272L, Fall 2023, Namal
University), built as a group of three using JK flip-flops wired as T flip-flops
and discrete gates, simulated in Logisim and tested on a breadboard
([original report](docs/original_dld_project_report.pdf)).

This repository is a later HDL redesign, not a translation of that circuit:
it runs North-South and East-West as pairs and adds timed yellow and all-red
intervals, reset handling and a self-checking testbench. The original circuit's
logic equations serve one signal at a time.

![Original breadboard build](docs/images/breadboard.jpg)

## FSM
```mermaid
stateDiagram-v2
    [*] --> ALL_RED_B : reset
    ALL_RED_B --> NS_GREEN : 2 s
    NS_GREEN --> NS_YELLOW : 10 s
    NS_YELLOW --> ALL_RED_A : 3 s
    ALL_RED_A --> EW_GREEN : 2 s
    EW_GREEN --> EW_YELLOW : 10 s
    EW_YELLOW --> ALL_RED_B : 3 s
```

## 12 signals on 10 LEDs
| Signal | LED | Nexys 3 |
|---|---|---|
| Way1-Way4 Green/Yellow | `leds[7:0]` | LD7-LD0 |
| NS red (Way1 + Way3) | `leds[8]` | Pmod JA1 |
| EW red (Way2 + Way4) | `leds[9]` | Pmod JA2 |

The Nexys 3 has 8 user LEDs, so the two reds need external LEDs. Without them,
a direction with green and yellow both off is red.

## Simulate
```bash
iverilog -g2001 -Wall -o traffic.vvp src/*.v sim/tb_traffic_controller.v
vvp traffic.vvp
gtkwave tb_traffic_controller.vcd
```

## Program the board
See [ISE steps](docs/ise_steps.md) and [constraints](constraints/nexys3.ucf).

Educational design, not for real traffic control.
