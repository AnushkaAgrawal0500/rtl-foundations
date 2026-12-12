`timescale 1ns/1ps

module shift_reg_tb;

localparam WIDTH=8;

reg clk=0;
reg rst,en,dir,load,serial_in;
reg [WIDTH-1:0]load_val;
wire [WIDTH-1:0]q;
wire serial_out;

 shift_reg #(.WIDTH(WIDTH)) dut(
.clk(clk),
.rst(rst),
.en(en),
        .dir(dir),
        .load(load),
        .serial_in(serial_in),
        .load_val(load_val),
        .q(q),
        .serial_out(serial_out)
    );
    
    always  #5 clk=~clk;
  
 reg[WIDTH-1:0]exp,nxt;
 integer k;
 always@(posedge clk)begin
 nxt=exp;
 if(rst)
 nxt={WIDTH{1'b0}};
 else if(load)
 nxt= load_val;
 else if(en)begin
 if(dir)begin
 
 for(k=0;k<WIDTH-1;k=k+1)
 nxt[k]=exp[k+1];
 nxt[WIDTH-1]=serial_in;
 end
 else begin
 for(k=WIDTH-1;k>0;k=k-1)
 nxt[k]=exp[k-1];
 nxt[0]=serial_in;
 end
 end
 exp<=nxt;
 end
 
 integer errors = 0;
    integer i;
    wire exp_out = dir ? exp[0] : exp[WIDTH-1];

    always @(negedge clk) begin
        if (q !== exp || serial_out !== exp_out) begin
            errors = errors + 1;
            if (errors <= 10)
                $display("MISMATCH t=%0t q=%b exp=%b | sout=%b exp_out=%b",
                         $time, q, exp, serial_out, exp_out);
        end
    end
    
  initial begin
       
        rst = 1; en = 0; dir = 0; load = 0; serial_in = 0; load_val = 0;
        repeat (2) @(negedge clk);
        rst = 0;

     
        en = 1; dir = 0;                                      
        serial_in = 1; @(negedge clk);
        serial_in = 0; @(negedge clk);
        serial_in = 1; @(negedge clk);
        serial_in = 1; @(negedge clk);
        serial_in = 0; repeat (WIDTH) @(negedge clk);          
        load = 1; load_val = 8'hA5; @(negedge clk); load = 0; 
        dir = 1; repeat (WIDTH + 2) @(negedge clk);            
        en = 0; repeat (4) @(negedge clk);                    
        rst = 1; @(negedge clk); rst = 0;                     

      
        for (i = 0; i < 10000; i = i + 1) begin
            @(negedge clk);
            rst       = (($urandom % 25) == 0);
            load      = (($urandom % 10) == 0);
            en        = $urandom;
            dir       = $urandom;
            serial_in = $urandom;
            load_val  = $urandom;
        end

        @(negedge clk);
        if (errors == 0)
            $display("PASS: 0 errors");
        else
            $display("FAIL: %0d errors", errors);

        $finish;
    end

endmodule  
 
 
 
 
 
 
    
