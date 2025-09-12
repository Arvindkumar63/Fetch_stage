class monitor extends uvm_monitor;
  `uvm_component_utils(monitor)
  seq_item tr;
  uvm_analysis_port #(seq_item) ap_port;
  virtual intf vif;
   function new (string name ="",uvm_component parent);
    super.new(name,parent);
  endfunction
  
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
     ap_port=new("ap_port",this);
    if(!(uvm_config_db#(virtual intf)::get(this,"","vif",vif)))
      `uvm_fatal("UVM_DRV", "not able to retrieve data from intf")
  endfunction
  
  task run_phase(uvm_phase phase);
    tr=seq_item::type_id::create("tr",this);
    `uvm_info("mon","mon is fetching",UVM_LOW)
    forever begin
      
      @(posedge vif.clk);
       tr.icache_req_valid=vif.icache_req_valid;
      tr.icache_req_addr=vif.icache_req_addr;
      tr.icache_req_ready=vif.icache_req_ready;
      tr.icache_resp_valid=vif.icache_resp_valid;
      tr.icache_resp_data=vif.icache_resp_data;
      tr.icache_resp_addr=vif.icache_resp_addr;
      tr.icache_resp_error=vif.icache_resp_error;
      tr.icache_miss=vif.icache_miss;
//       tr.icache_fill_valid=vif.icache_fill_valid;
//       tr.icache_fill_addr=vif.icache_fill_addr;
//       tr.icache_fill_data=vif.icache_fill_data;
      tr.icache_invalidate=vif.icache_invalidate;
      tr.icache_flush_done=vif.icache_flush_done;
      
      end
    endtask
endclass
      