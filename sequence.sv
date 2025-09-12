class sequenc extends uvm_sequence #(seq_item);
   `uvm_object_utils(sequenc)
    seq_item tr;
   function new (string name ="");
    super.new(name);
  endfunction
    
  task body();
    tr=seq_item::type_id::create("tr");
    repeat(2)begin
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0123;tr. icache_invalidate==0;})
      #1;
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0123;tr. icache_invalidate==0;})
      
      #1;
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0163;tr. icache_invalidate==0;})
      
      #1;
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0173;tr. icache_invalidate==0;})
      
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0183;tr. icache_invalidate==0;})
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0193;tr. icache_invalidate==0;})
      
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0203;tr. icache_invalidate==0;})
      
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0213;tr. icache_invalidate==0;})
    
    #1;
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0223;tr. icache_invalidate==0;})
      #1;
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0233;tr. icache_invalidate==0;})
      #1;
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0243;tr. icache_invalidate==0;})
      #1;
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0253;tr. icache_invalidate==0;})
      #5;
       `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0253;tr. icache_invalidate==0;})
      #1;
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0263;tr. icache_invalidate==0;})
      #5;
       `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0263;tr. icache_invalidate==0;})
     #1; 
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0273;tr. icache_invalidate==0;})
      #5;
      `uvm_do_with(tr,{tr.icache_req_valid==1;tr.icache_req_addr==64'h0000_0000_0000_0273;tr. icache_invalidate==0;})
    end
    
  endtask
endclass