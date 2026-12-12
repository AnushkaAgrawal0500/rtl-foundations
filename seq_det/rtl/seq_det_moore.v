//1011 detector using moore machine

module seq_det_moore (
input clk,rst,in,
output out);

reg [2:0]state,next_state;
localparam [2:0]S0 = 3'd0, //state encoding 
                S1= 3'd1,
                S2= 3'd2,
                S3=3'd3,
                S4=3'd4;
                
  always@(*)begin
  case(state)
  S0: next_state= (in==0)?  S0: S1;
   S1: next_state= (in==0)?  S2: S1;
     S2: next_state= (in==0)?  S0: S3;
       S3: next_state= (in==0)?  S2: S4;
         S4: next_state= (in==0)?  S2: S1;
         default: next_state= S0;
         endcase
         end
         
         
         always@(posedge clk)begin
         if(rst)
         state<= S0;
         else 
         state<= next_state;
         end
         
         assign out= (state==S4);
         endmodule