`timescale 1ns / 1ps
module tb_traffic_controller;
    localparam DIV = 4, G = 5, Y = 2, AR = 1;
    localparam [9:0] ALL_RED = 10'h300, NS_GREEN = 10'h211, NS_YELLOW = 10'h222,
                     EW_GREEN = 10'h144, EW_YELLOW = 10'h188;

    reg        clk, reset, monitor_en;
    reg  [9:0] prev;
    wire [9:0] leds;
    integer    errors;

    traffic_top_10led #(.SIMULATION(1), .SIM_DIVISOR(DIV), .GREEN_TICKS(G),
                        .YELLOW_TICKS(Y), .ALLRED_TICKS(AR))
        dut (.clk(clk), .reset(reset), .leds(leds));

    initial clk = 1'b0;
    always #5 clk = ~clk;                // 100 MHz

    task fail;
        input [8*40-1:0] msg;
        begin
            errors = errors + 1;
            $display("FAIL t=%0t leds=%b : %0s", $time, leds, msg);
        end
    endtask

    task check_phase;
        input [9:0]   expected;
        input integer ticks;
        integer cycles;
        begin
            if (leds !== expected) fail("wrong phase");
            cycles = 0;
            while (leds === expected && cycles <= ticks * DIV) begin
                cycles = cycles + 1;
                @(negedge clk);
            end
            if (cycles != ticks * DIV) fail("wrong phase duration");
        end
    endtask

    task wait_for_ns_green;
        integer cycles;
        begin
            cycles = 0;
            while (leds === ALL_RED && cycles <= (AR + 2) * DIV) begin
                cycles = cycles + 1;
                @(negedge clk);
            end
            if (cycles < AR * DIV) fail("startup all-red too short");
            if (leds !== NS_GREEN) fail("NS green did not follow all-red");
        end
    endtask

    task full_cycle;
        begin
            check_phase(NS_GREEN, G);  check_phase(NS_YELLOW, Y); check_phase(ALL_RED, AR);
            check_phase(EW_GREEN, G);  check_phase(EW_YELLOW, Y); check_phase(ALL_RED, AR);
        end
    endtask

    // Safety invariants, every clock
    always @(negedge clk) if (monitor_en) begin
        if (^leds === 1'bx) fail("unknown value");
        if ((dut.red | dut.yellow | dut.green) !== 4'hF ||
            ((dut.red & dut.yellow) | (dut.red & dut.green) |
             (dut.yellow & dut.green)) !== 4'h0)
            fail("each way needs exactly one lamp");
        if ((|{leds[5:4], leds[1:0]}) && (|{leds[7:6], leds[3:2]}))
            fail("conflicting directions");
        if (((|{prev[5:4], prev[1:0]}) && (|{leds[7:6], leds[3:2]})) ||
            ((|{prev[7:6], prev[3:2]}) && (|{leds[5:4], leds[1:0]})))
            fail("all-red clearance skipped");
        prev = leds;
    end

    initial begin
        $dumpfile("tb_traffic_controller.vcd");
        $dumpvars(0, tb_traffic_controller);
        errors = 0; monitor_en = 0; prev = ALL_RED; reset = 1;
        repeat (5) @(negedge clk);
        monitor_en = 1;
        if (leds !== ALL_RED) fail("reset is not all-red");

        reset = 0;
        wait_for_ns_green;
        full_cycle;
        full_cycle;

        check_phase(NS_GREEN, G); check_phase(NS_YELLOW, Y); check_phase(ALL_RED, AR);
        repeat (DIV + 1) @(negedge clk);
        if (leds !== EW_GREEN) fail("not in EW green before reset");
        reset = 1;
        repeat (3) @(negedge clk);
        repeat (5 * DIV) begin
            if (leds !== ALL_RED) fail("all-red not held in reset");
            @(negedge clk);
        end

        reset = 0;
        wait_for_ns_green;
        full_cycle;

        if (errors == 0) $display("PASS: all tests passed");
        else             $display("FAILED: %0d error(s)", errors);
        $finish;
    end

    initial begin #100000; $display("FAILED: timeout"); $finish; end
endmodule
