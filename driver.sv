class driver extends uvm_driver#(seq_item);
  `uvm_component_utils(driver)
  seq_item tr;
  virtual intf vif;
   function new (string name ="",uvm_component parent);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
  super.build_phase(phase);
    tr=seq_item::type_id::create("tr",this);
    if(!(uvm_config_db#(virtual intf)::get(this,"","vif",vif)))
      `uvm_fatal("UVM_DRV", "not able to retrieve data from intf")
  endfunction
      
      
       task run_phase(uvm_phase phase);
   // tr=seq_item::type_id::create("seq_item",this);
    `uvm_info("DRV","Drv is fetching data",UVM_LOW)
    forever begin
      @(posedge vif.clk);
      seq_item_port.get_next_item(tr);
      vif.icache_req_valid<=tr.icache_req_valid;
      vif.icache_req_addr<=tr.icache_req_addr;
//       vif.icache_fill_valid<=tr.icache_fill_valid;
//       vif.icache_fill_addr<=tr.icache_fill_addr;
//       vif.icache_fill_data<=tr.icache_fill_data;
      vif.icache_invalidate<=tr.icache_invalidate;
    //  wait (vif.icache_req_ready == 1'b1);
    @(posedge vif.clk); // sample on next posedge to ensure req accepted
//  vif.icache_req_valid <= 1'b0;
//     vif.icache_invalidate <= 1'b0;
      seq_item_port.item_done();
       end
    endtask
  	
    // fill_dram
    // req_inst_data with next cache line
    // resp_dram_and_fill_sram with next cache line
    // req_same_cache_line
    
endclass