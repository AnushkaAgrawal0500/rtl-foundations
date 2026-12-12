module shift_reg #(parameter WIDTH=8)(
input serial_in,clk,en,dir,rst,load,
output reg [WIDTH-1:0]q,
input  [WIDTH-1:0]load_val,
output serial_out);

always@(posedge clk)begin

if(rst)
q<=0;
else if(load)
q<=load_val;
else if(en && dir)   //dir=1 means shift right
q<=  {serial_in, q[WIDTH-1:1]};
else if(en && !dir)
q<= {q[WIDTH-2:0], serial_in};
end
assign serial_out = (dir==1)? q[0] :q[WIDTH-1] ; 
endmodule

