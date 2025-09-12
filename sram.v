 
module sram(datain,dataout,addr,cs,we,rd,clk,rst);
   
  input [63:0]datain;
  output reg [63:0]dataout;
  input [8:0]addr;
  input cs,we,rd,clk,rst;
  
  reg [63:0]mem[1023:0];
  integer i;
  
  always@(posedge clk or posedge rst) begin
    if (rst)begin
      dataout<=0;
      for(i=0;i<1023;i=i+1)begin
        mem[i]<=0;
    end
      
    end
    else begin
      if(cs ==1'b1) begin
      if (we==1'b1 &&rd ==1'b0)begin
        mem[addr]<=datain;
        $display("writing data in sram DUT: %0h\t%0d\t%0h",mem[addr], addr, datain);
      end
      
      else if (we==1'b0 && rd==1'b1)begin
        dataout<=mem[addr];
        $display("reading data in sram DUT: %0h\t%0d\t%0h",dataout, addr, mem[addr]);
      end
    end
  end
  end
endmodule