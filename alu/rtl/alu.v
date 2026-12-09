module alu #(parameter WIDTH=8)(
input [WIDTH-1:0]a, b, 
input [2:0]op ,
output reg [WIDTH-1:0] result, 
output reg carry,overflow,
output zero, negative);
wire [WIDTH:0] add_sum;
wire [WIDTH:0] sub_sum;

assign add_sum= {1'b0,a}+{1'b0,b};
assign sub_sum= {1'b0,a}+{1'b0,~b}+{{WIDTH{1'b0}},1'b1};

always@(*)begin
result= {WIDTH{1'b0}};
carry= 1'b0;
overflow=1'b0;

case (op)
3'b000: begin
result= add_sum[WIDTH-1:0];
carry= add_sum[WIDTH];
overflow= (a[WIDTH-1] == b[WIDTH-1]) && (result[WIDTH-1] != a[WIDTH-1]);
end
3'b001: begin
result= sub_sum[WIDTH-1:0];
carry= sub_sum[WIDTH];
overflow= (a[WIDTH-1] != b[WIDTH-1]) && (result[WIDTH-1] != a[WIDTH-1]);
end

3'b010 :result=  a&b ;
3'b011 :result=  a|b ;
3'b100 :result=  a^b ;
3'b101 :result=  a<<b[$clog2(WIDTH)-1:0];
3'b110 :result=  a>>b[$clog2(WIDTH)-1:0];
3'b111: result = (a < b) ? {{(WIDTH-1){1'b0}}, 1'b1} : {WIDTH{1'b0}};
default: result = {WIDTH{1'b0}};
endcase
end

assign negative= (result[WIDTH-1]) ?1:0;
assign zero = (result=={WIDTH{1'b0}});


endmodule

