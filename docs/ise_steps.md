# Programming the Nexys 3 with Xilinx ISE

1. Open **ISE Project Navigator** > **New Project**, top-level source type **HDL**.
2. Select Spartan6, **XC6SLX16**, **CSG324**, speed **-3**, language **Verilog**.
3. **Project > Add Copy of Source**: the three files in `src/` and `constraints/nexys3.ucf`.
4. For simulation, also add `sim/tb_traffic_controller.v` (Simulation view).
5. Set `traffic_top_10led` as top module.
6. Run **Synthesize - XST**, then **Implement Design** (Translate, Map, Place & Route),
   then **Generate Programming File**.
7. Connect the board by USB and open **Configure Target Device** (iMPACT).
8. Double-click **Boundary Scan**, choose **Output > Cable Auto Connect**.
9. Right-click > **Initialize Chain**, then assign `traffic_top_10led.bit`.
10. Right-click the FPGA icon > **Program**.

Original lab notes (LED blink task on the same tools):
[xilinx_ise_programming_guide.pdf](xilinx_ise_programming_guide.pdf)
