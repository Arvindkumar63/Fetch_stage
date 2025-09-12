interface intf(input logic clk,rst);
  
  logic icache_req_valid  ;
  logic [63:0] icache_req_addr   ;
  logic icache_req_ready  ;
  logic icache_resp_valid ;
  logic [63:0]icache_resp_data  ;
  logic [63:0]icache_resp_addr  ;
  logic icache_resp_error ;
  logic icache_miss       ;
//   logic icache_fill_valid ;
//   logic [63:0]icache_fill_addr  ;
//   logic [63:0]icache_fill_data  ;
  logic icache_invalidate ;
  logic icache_flush_done ;
  
  endinterface