module sync_fifo #(parameter WIDTH =8, DEPTH =16)(
input clk, rst,wr_en,rd_en,
input [WIDTH-1:0]wr_data,
output reg [WIDTH-1:0] rd_data,
output full, empty);

localparam AW=$clog2(DEPTH); //box number 
reg [AW-1:0]wptr,rptr;
reg [AW:0]count;
reg[WIDTH-1:0] mem [0:DEPTH-1];

assign full= (count== DEPTH);
assign empty =(count==0);

wire do_wr= wr_en && !full ;
wire do_rd= rd_en && !empty;

always@(posedge clk)begin
if(rst)begin
wptr<= 0;
rptr<=0;
count<=0;
rd_data<=0;
end
else begin
if(do_wr) begin
 mem[wptr]<=wr_data;
 wptr<= (wptr==DEPTH-1)? 0: wptr+1;
 end
 if(do_rd)begin
  rd_data<= mem[rptr];
  rptr<= (rptr==DEPTH-1)?0: rptr+1;
  end
  case ({do_wr,do_rd})
  2'b10: count<= count+1;
  2'b01: count<=count-1;
  default: count<=count;
  
  endcase
  end
  end
  endmodule
  
  

  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  