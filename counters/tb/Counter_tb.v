`timescale 1ns/1ps

module Counter_tb;
localparam WIDTH=8;

reg clk=0;
reg rst,en,load,up_down;
reg [WIDTH-1:0]load_val;
wire [WIDTH-1:0]count;

Counter #(.WIDTH(WIDTH))
dut (.clk(clk),.rst(rst),.en(en),.load(load),.up_down(up_down),.load_val(load_val),.count(count));

always#5 clk=~clk;

reg [WIDTH-1:0]exp;
always@(posedge clk)begin
if(rst)
exp<=0;
else if(load)
exp<=load_val;
else if(en &up_down) 
exp<=exp+1;
else if(en&~up_down) exp<=exp-1;
end 

integer errors=0;
integer i;

always@(negedge clk)begin
if(count!== exp)begin
errors=errors+1;
if(errors<=10)
$display("MISMATCH t=%0t got=%h exp=%h",$time,count,exp);
end
end

initial begin
rst=1; en=0;load=0;up_down=1;load_val=0;
repeat(2)@(negedge clk);
rst=0;

en=1;up_down=1;repeat(260)@(negedge clk);
up_down=0; repeat(260)@(negedge clk);
load = 1; load_val = 8'hF0; @(negedge clk);         // parallel load 0xF0
        load = 0;            repeat (3) @(negedge clk);     // count down 3 cycles from 0xF0
        en = 0;              repeat (5) @(negedge clk);     // hold value while en = 0
        en = 1; load = 1; load_val = 8'h55; @(negedge clk); // priority check: load beats en
        load = 0;
        rst = 1; load = 1;   @(negedge clk);                // priority check: rst beats load
        rst = 0; load = 0;   @(negedge clk);
        
        for(i=0;i<10000;i=i+1)begin
        @(negedge clk);
rst      = (($urandom % 20) == 0); // ~5% chance of reset
            load     = (($urandom % 8)  == 0); // ~12.5% chance of load
            en       = $urandom;
            up_down  = $urandom;
            load_val = $urandom;
        end
        
        
 @(negedge clk);
 if(errors==0)
 $display("Pass :0 errors");
 else 
 $display("Fail:%0d errors",errors);
 
 $finish;
 end
 endmodule







