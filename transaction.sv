class seq_item extends uvm_sequence_item;
   rand bit icache_req_valid  ;
  rand bit [63:0] icache_req_addr   ;
   bit icache_req_ready  ;
   bit icache_resp_valid ;
   bit [63:0]icache_resp_data  ;
   bit [63:0]icache_resp_addr  ;
   bit icache_resp_error ;
   bit icache_miss       ;
//   rand bit icache_fill_valid ;
//   rand bit [63:0]icache_fill_addr  ;
//   rand bit [63:0]icache_fill_data  ;
  rand bit icache_invalidate ;
   bit icache_flush_done ; 
  
  
   `uvm_object_utils_begin(seq_item)
   
  `uvm_field_int(icache_req_valid,UVM_ALL_ON)
  `uvm_field_int(icache_req_addr,UVM_ALL_ON)
  `uvm_field_int(icache_req_ready,UVM_ALL_ON)
  `uvm_field_int(icache_resp_valid,UVM_ALL_ON)
  `uvm_field_int(icache_resp_data,UVM_ALL_ON)
  `uvm_field_int(icache_resp_addr,UVM_ALL_ON)
  `uvm_field_int(icache_resp_error,UVM_ALL_ON)
  `uvm_field_int(icache_miss,UVM_ALL_ON)
  //`uvm_field_int(icache_fill_valid,UVM_ALL_ON)
  //`uvm_field_int(icache_fill_addr,UVM_ALL_ON)
  //`uvm_field_int(icache_fill_data,UVM_ALL_ON)
  `uvm_field_int(icache_invalidate,UVM_ALL_ON)
  `uvm_field_int(icache_flush_done,UVM_ALL_ON)
  `uvm_object_utils_end
  
  function new (string name="sumanth");
    super.new(name);
  endfunction
  endclass