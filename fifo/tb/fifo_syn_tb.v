`timescale 1ns/1ps
module fifo_syn_tb;
localparam WIDTH=8;
localparam DEPTH=8;
reg  clk=0;
reg rst, rd_en,wr_en;
reg [WIDTH-1:0]wr_data;
wire [WIDTH-1:0]rd_data;
wire full, empty;

sync_fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH)) dut(
.clk(clk),
.rst(rst),
.rd_en(rd_en),
.wr_en(wr_en),
.wr_data(wr_data),
.rd_data(rd_data),
.full(full),
.empty(empty));

always #5 clk=~clk;

  reg [WIDTH-1:0] ref_q[0:16383];
  integer head=0;
  integer tail=0;
  reg [WIDTH-1:0]exp_rd_data=0;
  integer errors=0;
  integer i;
  integer n_wr_full = 0, n_rd_empty = 0, n_rw_full = 0, n_rw_empty = 0;
  
  task step_cycle;
  input r_val;
  input w_val;
  input rd_val;
  input[WIDTH-1:0]d_val;
  reg exp_full_now;
  reg exp_empty_now;
  reg will_wr;
  reg will_rd;
  begin
  
  @(negedge clk) ;
  rst= r_val;
  wr_en= w_val;
  rd_en= rd_val;
  wr_data= d_val;
  
  exp_full_now= ((tail-head)==DEPTH);
  exp_empty_now= ((tail-head)==0);
  will_wr= w_val && !exp_full_now;
  will_rd= rd_val && !exp_empty_now;
  
  if (!r_val) begin
     if (w_val && exp_full_now)            n_wr_full  = n_wr_full  + 1;
     if (rd_val && exp_empty_now)          n_rd_empty = n_rd_empty + 1;
     if (w_val && rd_val && exp_full_now)  n_rw_full  = n_rw_full  + 1;
     if (w_val && rd_val && exp_empty_now) n_rw_empty = n_rw_empty + 1;
            end
  
  
  @(posedge clk);
  #1;
  
  if(r_val)begin
  head=0;
  tail=0;
  exp_rd_data=0;
  end
  else begin
  if(will_wr) begin
  ref_q[tail]= d_val;
  tail =tail+1;
  end
  
  if(will_rd)begin
  exp_rd_data= ref_q[head];
  head=head+1;
  end
  end
  
if (rd_data !== exp_rd_data ||full    !== ((tail - head) == DEPTH) || empty   !== (tail == head)) begin
    errors = errors + 1;
    if (errors <= 10)
      $display("MISMATCH t=%0t rst=%b wr=%b rd=%b | rd_data=%h(exp %h) full=%b(exp %b) empty=%b(exp %b)",$time, r_val, w_val, rd_val,
                    rd_data, exp_rd_data, full, ((tail - head) == DEPTH), empty, (tail == head));
            end
        end
    endtask  
    
    always @(negedge clk) begin
        if (!rst && full && empty) begin
            errors = errors + 1;
            $display("INVARIANT FAIL t=%0t: full and empty both 1", $time);
        end
    end
    
   initial begin
        rst = 1; wr_en = 0; rd_en = 0; wr_data = 0;
        step_cycle(1, 0, 0, 8'h00);
        step_cycle(1, 0, 0, 8'h00);

        for (i = 0; i < DEPTH; i = i + 1)
            step_cycle(0, 1, 0, 8'hA0 + i);
        step_cycle(0, 1, 0, 8'hFF);

        step_cycle(0, 1, 1, 8'hEE);

        for (i = 0; i < 4; i = i + 1)
            step_cycle(0, 1, 1, 8'hB0 + i);

        for (i = 0; i < DEPTH + 2; i = i + 1)
            step_cycle(0, 0, 1, 8'h00);

        step_cycle(0, 1, 1, 8'h55);

        step_cycle(0, 1, 0, 8'h11);
        step_cycle(0, 1, 0, 8'h22);
        step_cycle(0, 1, 0, 8'h33);
        step_cycle(1, 0, 0, 8'h00);

      for (i = 0; i < 10000; i = i + 1) begin
            if ((i / 500) % 2 == 0)
                step_cycle((({$random} % 100) == 0), (({$random} % 4) != 0), (({$random} % 4) == 0), $random & 8'hFF);
            else
                step_cycle((({$random} % 100) == 0), (({$random} % 4) == 0), (({$random} % 4) != 0), $random & 8'hFF);
        end

        if (errors == 0)
            $display("PASS: 0 errors | cov: wr_full=%0d rd_empty=%0d rw_full=%0d rw_empty=%0d",
                     n_wr_full, n_rd_empty, n_rw_full, n_rw_empty);
        else
            $display("FAIL: %0d errors", errors);

        $finish;
    end

endmodule 
    
 