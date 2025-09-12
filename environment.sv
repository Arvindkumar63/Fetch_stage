class environment extends uvm_env;
  `uvm_component_utils(environment)
  agent agt;
//  dagent agnt;
  //scoreboard sbd;
  function new (string name ="",uvm_component parent);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
     super.build_phase(phase);
    agt=agent::type_id::create("agt",this);
  //  agnt=dagent::type_id::create("agnt",this);
  // sbd=scoreboard::type_id::create("sbd",this);
  endfunction
  
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    `uvm_info("ENV","data at ENV",UVM_LOW)
   // agt.mon.ap_port.connect(sbd.sbd_imp);
    
  endfunction
  
  function void end_of_elaboration();
    uvm_top.print_topology();
  endfunction
  
endclass