`timescale 1ns/1ps

module seq_det_tb;

reg clk=0;
reg rst, in;
wire out_moore, out_mealy;

seq_det_moore u_moore(  
.clk(clk),
.rst(rst),
.in(in),
.out(out_moore));

seq_det_mealy u_mealy(
.clk(clk),
.rst(rst),
.in(in),
.out(out_mealy));

always #5 clk=~clk;

reg[3:0]history;
always@(posedge clk)begin
if(rst)
history<= 4'b0000;
else 
history<= {history[2:0],in};
end

integer errors=0;
integer i;

task
step_bit;
input r_val;
input in_val;
begin
@(negedge clk);
rst=r_val;
in=in_val;
#1;

if(out_mealy !==({history[2:0],in} ==4'b1011))begin
errors=errors+1;
if(errors<=10)
$display ("MEALY MISMATCH t=%0t history=%b in=%b got=%b exp=%b",
                             $time, history, in, out_mealy, ({history[2:0], in} == 4'b1011));
end

@(posedge clk);
#1;
if(out_moore!==(history == 4'b1011)) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("MOORE MISMATCH t=%0t history=%b got=%b exp=%b",
                             $time, history, out_moore, (history == 4'b1011));
            end
        end
    endtask
    
    
    initial begin
        rst = 1; in = 0;
        repeat (2) @(posedge clk);

        step_bit(0, 1); step_bit(0, 0); step_bit(0, 1); step_bit(0, 1);
        step_bit(0, 0); step_bit(0, 1); step_bit(0, 1);

        step_bit(0, 0); step_bit(0, 1); step_bit(0, 1); step_bit(0, 0); step_bit(0, 1); step_bit(0, 1);

        step_bit(0, 0); step_bit(0, 1); step_bit(0, 0); step_bit(0, 1);
        step_bit(0, 0); step_bit(0, 1); step_bit(0, 1);

        step_bit(0, 1); step_bit(0, 0); step_bit(0, 1);
        step_bit(1, 0);
        step_bit(0, 1);

        for (i = 0; i < 10000; i = i + 1) begin
            step_bit((($random % 50) == 0), $random & 1'b1);
        end

        if (errors == 0)
            $display("PASS: 0 errors (Moore + Mealy verified over 10,000 random cycles)");
        else
            $display("FAIL: %0d errors", errors);

        $finish;
    end

endmodule
    
    












