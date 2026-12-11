module Counter #(parameter WIDTH=8)(
input clk,
input rst,
input load,
input en,
input up_down,
input [WIDTH-1:0]load_val,
output reg[WIDTH-1:0 ] count);

always@(posedge clk)begin
if(rst)
count<=0;
else
begin
if(load)
count<=load_val;
else
if(en& up_down)
count<= count+1;
else if(en&~up_down)
count<=count-1;
end
end
endmodule