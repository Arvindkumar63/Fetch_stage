`include "interface.sv"
`include "transaction.sv"
`include "sequence.sv"
`include "sequencer.sv"
`include "driver.sv"
`include "monitor.sv"
`include "agent.sv"
//`include "scoreboard.sv"
`include "environment.sv"
`include "test.sv"

`include "uvm_pkg.sv"
import uvm_pkg::*;



`timescale 1ns/1ps

module top;
  
  
  reg clk,rst;
  
   intf pif(clk,rst);
  icache_2way_fsm_dram dut( .clk(clk),.rst(rst),.icache_req_valid(pif.icache_req_valid),
           .icache_req_addr(pif.icache_req_addr),
 
           .icache_req_ready(pif.icache_req_ready),

           .icache_resp_valid(pif.icache_resp_valid),
           .icache_resp_data(pif.icache_resp_data),

           .icache_resp_addr(pif.icache_resp_addr),

           .icache_resp_error(pif.icache_resp_error),
           .icache_miss(pif.icache_miss),

    
    //       .icache_fill_valid(pif.icache_fill_valid),
      //     .icache_fill_addr(pif.icache_fill_addr),
//
  //         .icache_fill_data(pif.icache_fill_data),

           .icache_invalidate(pif.icache_invalidate),
                           .icache_flush_done(pif.icache_flush_done));
  
  always #5 clk=~clk;
  
  
  initial begin
	clk=0;
    rst=1;

    repeat (2)@(posedge clk);
    rst=0;
    #1;
//      for (int i = 0; i < 128; i = i + 1) begin
//         dut.u_dram.dmem[i] = 64'h0000000000F80FB3 + i;
//     end
   
    
    dut.u_dram.dmem[12'h123] = 64'h0000000000F80FB3;
//     dut.u_dram.dmem[12'h123]=64'h0000000000F80FB3;
//      dut.u_sram0.mem[12'h123] = 64'hCAFEBABE_CAFEBABE;
  
    
    dut.u_dram.dmem[12'h163] = 64'h00000000400F8FB3;
    dut.u_dram.dmem[12'h173] = 64'h0000000002628533;
    dut.u_dram.dmem[12'h183] = 64'h0000000002528533;
    dut.u_dram.dmem[12'h193] = 64'h0000000000228533;
    dut.u_dram.dmem[12'h203] = 64'h0000000000038583;
    dut.u_dram.dmem[12'h213] = 64'h0000000000039583;
    dut.u_dram.dmem[12'h223] = 64'h000000000003a583;
    dut.u_dram.dmem[12'h233] = 64'h000000000003b583;
    dut.u_dram.dmem[12'h243] = 64'h0000000000c38023;
    dut.u_sram0.mem[9'h253] = 64'h0000000000c39023;
    dut.u_sram1.mem[9'h263] = 64'h0000000000c3a023;
    dut.u_sram1.mem[9'h273] = 64'h0000000000c3b023;
  end
  
  initial begin
    uvm_config_db#(virtual intf)::set(null,"*","vif",pif);
  
  end
  
  initial begin
   run_test("test");
  end
  initial begin
    $dumpfile("mem.vcd");
    $dumpvars;
  end
  
endmodule
  