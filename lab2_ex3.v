// ============================================================================
// DSD Lab 2 - Experiment 3 : Latch versus flip-flop, reset styles, register
// Board : Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// KEY[0] = manual clock (active-low button, rising edge on press after invert)
// KEY[1] = active-low reset
// Requires hex7seg from lab2_ex1.v (include that file in the Quartus project).
// ============================================================================

// Level-sensitive D latch: transparent when g=1, holds when g=0.
// Inferred latch is INTENTIONAL in Experiment 3.
module d_latch (input g, input d, output reg q);
  always @(*) begin
    if (g)
      q = d;
  end
endmodule

// Positive-edge D flip-flop with asynchronous, active-low reset.
module dff_async (input clk, input rst_n, input d, output reg q);
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      q <= 1'b0;
    else
      q <= d;
  end
endmodule

// Positive-edge D flip-flop with synchronous, active-low reset.
module dff_sync (input clk, input rst_n, input d, output reg q);
  always @(posedge clk) begin
    if (!rst_n)
      q <= 1'b0;
    else
      q <= d;
  end
endmodule

// Parameterized N-bit register, asynchronous reset and synchronous load enable.
module reg_en #(parameter N = 8)
  (input clk, input rst_n, input en, input [N-1:0] d,
   output reg [N-1:0] q);
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      q <= {N{1'b0}};
    else if (en)
      q <= d;
  end
endmodule

// ---------------------------------------------------------------------------
// Top level: lab2_ex3
// SW[0]     : one-bit data for latch and flip-flops
// SW[1]     : latch gate
// SW[2]     : 8-bit register enable
// SW[17:10] : 8-bit register data
// KEY[0]    : manual clock, pressed -> positive edge
// KEY[1]    : reset (pressed -> 0)
// LEDR[0]   : latch output
// LEDR[1]   : async-reset DFF output
// LEDR[2]   : sync-reset DFF output
// LEDR[17:10]: 8-bit register output
// LEDG[8]   : clock level; LEDG[0]: reset active
// HEX1, HEX0: 8-bit register output in hexadecimal
// ---------------------------------------------------------------------------
module lab2_ex3 (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
                 output [17:0] LEDR, output [8:0] LEDG,
                 output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk   = ~KEY[0];
  wire rst_n =  KEY[1];
  wire q_lat, q_async, q_sync;
  wire [7:0] q_reg;

  d_latch   u_lat   (.g(SW[1]), .d(SW[0]), .q(q_lat));
  dff_async u_async (.clk(clk), .rst_n(rst_n), .d(SW[0]), .q(q_async));
  dff_sync  u_sync  (.clk(clk), .rst_n(rst_n), .d(SW[0]), .q(q_sync));
  reg_en #(8) u_reg (.clk(clk), .rst_n(rst_n), .en(SW[2]),
                     .d(SW[17:10]), .q(q_reg));

  assign LEDR = {q_reg, 7'b0, q_sync, q_async, q_lat};
  assign LEDG = {clk, 7'b0, ~rst_n};

  hex7seg h0 (.hex(q_reg[3:0]), .seg(HEX0));
  hex7seg h1 (.hex(q_reg[7:4]), .seg(HEX1));
  assign HEX2 = 7'h7F;
  assign HEX3 = 7'h7F;
  assign HEX4 = 7'h7F;
  assign HEX5 = 7'h7F;
  assign HEX6 = 7'h7F;
  assign HEX7 = 7'h7F;
endmodule
