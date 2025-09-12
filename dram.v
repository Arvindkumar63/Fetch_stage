module dram(ddatain,ddataout,daddr,dcs,dwe,drd,clk,rst);
   
  input [63:0]ddatain;
  output reg [63:0]ddataout;
  input [11:0]daddr;
  input dcs,dwe,drd,clk,rst;
  
  reg [63:0]dmem[2047:0];
  integer i;
  
  always@(posedge clk or posedge rst) begin
    if (rst)begin
      ddataout<=0;
      for(i=0;i<2047;i=i+1)begin
        dmem[i]<=0;
    end
      
    end
    else begin
      if(dcs ==1'b1) begin
        if (dwe==1'b1 &&drd ==1'b0)begin
          dmem[daddr]<=ddatain;
          $display("writing data in dram DUT: %0h\t%0d\t%0h",dmem[daddr], daddr, ddatain);
      end
      
        else if (dwe==1'b0 && drd==1'b1)begin
          ddataout<=dmem[daddr];
          $display("reading data in dram DUT: %0h\t%0d\t%0h",ddataout, daddr, dmem[daddr]);
      end
    end
  end
  end
endmodule