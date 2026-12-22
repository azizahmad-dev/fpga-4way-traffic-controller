`timescale 1ns / 1ps
// 12 logical signals on 10 active-high LEDs.
// leds[7:0] : {Y4,G4,Y3,G3,Y2,G2,Y1,G1}   (Nexys 3 LD7..LD0)
// leds[8]   : NS red (Way1+Way3)           (external LED, Pmod JA1)
// leds[9]   : EW red (Way2+Way4)           (external LED, Pmod JA2)
module traffic_top_10led #(
    parameter CLK_FREQ_HZ  = 100000000,
    parameter SIMULATION   = 0,
    parameter SIM_DIVISOR  = 4,
    parameter GREEN_TICKS  = 10,
    parameter YELLOW_TICKS = 3,
    parameter ALLRED_TICKS = 2
) (
    input  wire       clk,
    input  wire       reset,
    output wire [9:0] leds
);
    wire       tick;
    wire [3:0] red, yellow, green;

    reg [1:0] rst_sync = 2'b11;          // Synchronizer + power-on reset
    always @(posedge clk) rst_sync <= {rst_sync[0], reset};
    wire rst = rst_sync[1];

    clock_divider #(
        .CLK_FREQ_HZ(CLK_FREQ_HZ), .SIMULATION(SIMULATION), .SIM_DIVISOR(SIM_DIVISOR)
    ) u_divider (.clk(clk), .reset(rst), .tick(tick));

    traffic_fsm #(
        .GREEN_TICKS(GREEN_TICKS), .YELLOW_TICKS(YELLOW_TICKS), .ALLRED_TICKS(ALLRED_TICKS)
    ) u_fsm (.clk(clk), .reset(rst), .tick(tick), .red(red), .yellow(yellow), .green(green));

    assign leds[7:0] = {yellow[3], green[3], yellow[2], green[2],
                        yellow[1], green[1], yellow[0], green[0]};
    assign leds[8] = red[0] & red[2];
    assign leds[9] = red[1] & red[3];
endmodule
