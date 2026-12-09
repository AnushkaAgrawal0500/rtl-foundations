`timescale 1ns/1ps

module tb_ALU_proj;
localparam WIDTH=8;

reg [WIDTH-1:0]a,b;
reg [2:0]op;
wire [WIDTH-1:0] result;
wire carry , overflow, zero, negative;

integer i;
integer mismatches;
reg [WIDTH +3:0]expected;

alu #(.WIDTH(WIDTH)) dut(
.a(a),
.b(b),
.op(op),
        .result(result),
        .carry(carry),
        .overflow(overflow),
        .zero(zero),
        .negative(negative)
    );
    
 function [WIDTH+3:0]ref_alu;
  input [WIDTH-1:0]fa,fb;
  input [2:0] fop;
  reg [WIDTH-1:0] fresult;
   reg fcarry,foverflow;
   reg fnegative,fzero;
   reg [WIDTH:0] fadd,fsub;
   
  begin
  fresult = {WIDTH{1'b0}};
  fcarry= 1'b0;
  foverflow= 1'b0;
  fadd = {1'b0,fa}+{1'b0,fb};
  fsub= {1'b0,fa}+{1'b0,~fb}+{{WIDTH{1'b0}},1'b1};
  
  case(fop)
  3'b000: begin
  fresult = fadd[WIDTH-1:0];
  fcarry = fadd[WIDTH];
  foverflow = (fa[WIDTH-1] == fb[WIDTH-1]) && (fresult[WIDTH-1] != fa[WIDTH-1]); 
 end
 
 3'b001: begin
 fresult = fsub[WIDTH-1:0];
 fcarry  = fsub[WIDTH];
 foverflow   = (fa[WIDTH-1] != fb[WIDTH-1]) && (fresult[WIDTH-1] != fa[WIDTH-1]);
  end
  
 3'b010: fresult = fa & fb;                                                 // AND
 3'b011: fresult = fa | fb;                                                 // OR
 3'b100: fresult = fa ^ fb;
 3'b101: fresult = fa << fb[$clog2(WIDTH)-1:0];                             // SLL
 3'b110: fresult = fa >> fb[$clog2(WIDTH)-1:0];                             // SRL
 3'b111: fresult = (fa < fb) ? {{(WIDTH-1){1'b0}}, 1'b1} : {WIDTH{1'b0}};   // SLT (unsigned)
 default: fresult = {WIDTH{1'b0}};
 endcase
 
 fzero = (fresult=={WIDTH{1'B0}});
 fnegative= fresult[WIDTH-1];
 
 ref_alu ={fresult,fcarry,foverflow,fzero,fnegative};
 end
 endfunction
 
 task check_vec;
 input [WIDTH-1:0]ta,tb_in;
 input[2:0]top;
 
 begin 
 a= ta;
 b= tb_in;
 op= top;
 
 #10;
 
 expected =ref_alu(ta,tb_in,top);
 
 if({result,carry,overflow,zero,negative}!== expected)begin
 mismatches= mismatches +1;
 
 if(mismatches<=10)begin
 $display("MISMATCH OP=%b a=%h b=%h |DUT: result =%h carry=%b overflow= %b  zero =%b negative=%b |EXP: result =%h carry=%b overflow=%b zero=%b  negative=%b)", top, ta, tb_in , result , carry,overflow, zero, negative, expected[WIDTH+3:4],expected[3],expected[2],expected[1],expected[0]);
 end
 end
 end
 endtask
 
 initial begin
  mismatches=0;
  
  check_vec(8'd127,8'd1,3'd000);
 check_vec(8'hFF,  8'hFF, 3'b000); 
  check_vec(8'h80,  8'hFF, 3'b000); 
  check_vec(8'd100, 8'hCE, 3'b000); 
  check_vec(8'd127, 8'hFF, 3'b001); 
  check_vec(8'd42,  8'd42, 3'b001); 
  check_vec(8'hA5,  8'd0,  3'b101); 
  check_vec(8'hA5,  8'd0,  3'b110); 
  check_vec(8'd5,   8'd10, 3'b111); 
   check_vec(8'hFF,  8'd1,  3'b111); 
   
   for (i=0;i<10000;i=i+1)
   begin
   check_vec($urandom ,$urandom ,$urandom & 3'b111);
   end
 
 if(mismatches==0)
 $display ("PASS : 10 DIRECTED +10000 RANDOM VECTORS, 0 mismatches");
 else
 $display("FAIL: %0D MISMATCHES FOUND",mismatches);
 $finish;
 end
 endmodule
 
 
 
 
 
 
 
 
   
   
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
    
    
    
    
    
    
    
    
    
    
    
    