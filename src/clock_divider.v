`timescale 1ns / 1ps
// One-clock-wide enable pulse. No gated or derived clocks.
module clock_divider #(
    parameter CLK_FREQ_HZ = 100000000,   // Nexys 3 oscillator
    parameter SIMULATION  = 0,
    parameter SIM_DIVISOR = 4
) (
    input  wire clk,
    input  wire reset,                   // Synchronous, active-high
    output reg  tick
);
    localparam integer DIVISOR = (SIMULATION != 0) ? SIM_DIVISOR : CLK_FREQ_HZ;
    reg [31:0] count;

    always @(posedge clk) begin
        if (reset) begin
            count <= 32'd0;
            tick  <= 1'b0;
        end else if (count >= DIVISOR - 1) begin
            count <= 32'd0;
            tick  <= 1'b1;
        end else begin
            count <= count + 32'd1;
            tick  <= 1'b0;
        end
    end
endmodule
