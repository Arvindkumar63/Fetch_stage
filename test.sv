class test extends uvm_test;
  `uvm_component_utils(test)
  environment env;
  sequenc seq;
  //dsequenc dseq;
  function new (string name ="",uvm_component parent);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env=environment::type_id::create("env",this);
    `uvm_info("test","test is fetching ",UVM_LOW)
  endfunction
  
  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    seq=sequenc::type_id::create("seq");
   
    seq.start(env.agt.sqr);
   
    #100;
    phase.drop_objection(this);
  endtask
  
endclass