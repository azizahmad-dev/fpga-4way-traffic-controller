`timescale 1ns / 1ps
// Moore FSM. Index: [0]=Way1(N) [1]=Way2(E) [2]=Way3(S) [3]=Way4(W)
module traffic_fsm #(
    parameter GREEN_TICKS  = 10,         // 1 to 65535
    parameter YELLOW_TICKS = 3,
    parameter ALLRED_TICKS = 2
) (
    input  wire       clk,
    input  wire       reset,
    input  wire       tick,
    output reg  [3:0] red,
    output reg  [3:0] yellow,
    output reg  [3:0] green
);
    localparam [2:0] S_NS_GREEN  = 3'd0, S_NS_YELLOW = 3'd1, S_ALL_RED_A = 3'd2,
                     S_EW_GREEN  = 3'd3, S_EW_YELLOW = 3'd4, S_ALL_RED_B = 3'd5;

    (* safe_implementation = "yes" *)
    reg [2:0]  state;
    reg [2:0]  next_state;
    reg [15:0] timer, duration;

    always @(*) begin
        case (state)
            S_NS_GREEN:  begin next_state = S_NS_YELLOW; duration = GREEN_TICKS;  end
            S_NS_YELLOW: begin next_state = S_ALL_RED_A; duration = YELLOW_TICKS; end
            S_ALL_RED_A: begin next_state = S_EW_GREEN;  duration = ALLRED_TICKS; end
            S_EW_GREEN:  begin next_state = S_EW_YELLOW; duration = GREEN_TICKS;  end
            S_EW_YELLOW: begin next_state = S_ALL_RED_B; duration = YELLOW_TICKS; end
            S_ALL_RED_B: begin next_state = S_NS_GREEN;  duration = ALLRED_TICKS; end
            default:     begin next_state = S_ALL_RED_B; duration = 16'd1;        end
        endcase
    end

    always @(posedge clk) begin
        if (reset) begin
            state <= S_ALL_RED_B;
            timer <= 16'd0;
        end else if (tick) begin
            if (timer >= duration - 16'd1) begin
                state <= next_state;
                timer <= 16'd0;
            end else begin
                timer <= timer + 16'd1;
            end
        end
    end

    always @(*) begin
        red = 4'b1111; yellow = 4'b0000; green = 4'b0000;   // Fail-safe
        case (state)
            S_NS_GREEN:  begin red = 4'b1010; green  = 4'b0101; end
            S_NS_YELLOW: begin red = 4'b1010; yellow = 4'b0101; end
            S_EW_GREEN:  begin red = 4'b0101; green  = 4'b1010; end
            S_EW_YELLOW: begin red = 4'b0101; yellow = 4'b1010; end
            default:     begin red = 4'b1111; end
        endcase
    end
endmodule
