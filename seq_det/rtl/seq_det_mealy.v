//overlapping 1011 sequence detector using mealy machine

module seq_det_mealy(
input clk, rst, in,
output out);

reg [1:0] state, next_state;
localparam  [1:0] S0= 2'd0,
                 S1=2'd1,
                 S2=2'd2,
                 S3=2'd3;
  

always@(*)begin
case(state)
S0: next_state= (in==0)? S0:S1 ;
S1: next_state= (in==0)? S2:S1 ;
S2: next_state= (in==0)?S0 :S3 ;
S3: next_state= (in==0)?S2 :S1 ;
default: next_state= S0;
endcase
end

always@(posedge clk )begin
if(rst)
state<= S0;
else 
state<= next_state;
end

assign out = (state==S3 && in);
endmodule