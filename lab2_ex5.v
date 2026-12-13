// ============================================================================
//  DSD Lab 2 - Experiment 5 : Shift registers - "Knight Rider" light bar and
//  8-bit LFSR pseudo-random generator
// ============================================================================

module knight_rider #(parameter N = 18)
  (input clk, input rst_n, input en, output reg [N-1:0] q);
  reg dir;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      q   <= {{(N-1){1'b0}}, 1'b1};
      dir <= 1'b1;
    end else if (en) begin
      if (dir) begin
        if (q[N-1]) begin
          q   <= {1'b0, q[N-1:1]};
          dir <= 1'b0;
        end else begin
          q   <= {q[N-2:0], 1'b0};
        end
      end else begin
        if (q[0]) begin
          q   <= {q[N-2:0], 1'b0};
          dir <= 1'b1;
        end else begin
          q   <= {1'b0, q[N-1:1]};
        end
      end
    end
  end
endmodule

module lfsr8 (input clk, input rst_n, input en, input load, input [7:0] seed,
              output reg [7:0] q);
  wire fb = q[7] ^ q[5] ^ q[4] ^ q[3];

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      q <= 8'h01;
    else if (load)
      q <= (seed == 8'h00) ? 8'h01 : seed;
    else if (en)
      q <= {q[6:0], fb};
  end
endmodule

module lab2_ex5 #(parameter integer CLK_HZ = 50_000_000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire t2, t5, t10, t20, tick;
  wire [7:0] rnd;

  tick_gen #(.N(CLK_HZ / 2))  g2  (.clk(clk), .rst_n(rst_n), .tick(t2));
  tick_gen #(.N(CLK_HZ / 5))  g5  (.clk(clk), .rst_n(rst_n), .tick(t5));
  tick_gen #(.N(CLK_HZ / 10)) g10 (.clk(clk), .rst_n(rst_n), .tick(t10));
  tick_gen #(.N(CLK_HZ / 20)) g20 (.clk(clk), .rst_n(rst_n), .tick(t20));
  assign tick = (SW[1:0] == 2'd0) ? t2 : (SW[1:0] == 2'd1) ? t5 :
                (SW[1:0] == 2'd2) ? t10 : t20;

  knight_rider #(18) u_kr  (.clk(clk), .rst_n(rst_n), .en(tick), .q(LEDR));
  lfsr8              u_rnd (.clk(clk), .rst_n(rst_n), .en(t5 & SW[2]), .load(~KEY[1]),
                            .seed(SW[17:10]), .q(rnd));

  assign LEDG = {8'b0, SW[2]};
  hex7seg h0 (.hex(rnd[3:0]),  .seg(HEX0));
  hex7seg h1 (.hex(rnd[7:4]),  .seg(HEX1));
  hex7seg h4 (.hex(SW[13:10]), .seg(HEX4));
  hex7seg h5 (.hex(SW[17:14]), .seg(HEX5));
  assign HEX2 = 7'h7F, HEX3 = 7'h7F, HEX6 = 7'h7F, HEX7 = 7'h7F;
endmodule
