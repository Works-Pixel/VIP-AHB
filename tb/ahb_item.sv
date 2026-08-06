class ahb_item extends uvm_sequence_item;
  rand bit write; rand bit[AHB_AW-1:0]addr; rand bit[AHB_DW-1:0]data;
  rand bit[2:0]size; rand hburst_e burst; rand bit[3:0]prot;
  htrans_e trans=NONSEQ_T; bit[AHB_DW-1:0]rdata; bit resp;
  int unsigned wait_cycles;
  constraint c_addr{addr inside{16'h0,16'h4,16'h8,16'hC};}
  constraint c_size{size inside{0,1,2}; solve size before addr;
    size==1->addr[0]==0;size==2->addr[1:0]==0;}
  constraint c_default_burst{soft burst==SINGLE;}
  `uvm_object_utils_begin(ahb_item)
    `uvm_field_int(write,UVM_DEFAULT) `uvm_field_int(addr,UVM_HEX)
    `uvm_field_int(data,UVM_HEX) `uvm_field_int(size,UVM_DEC)
    `uvm_field_enum(hburst_e,burst,UVM_DEFAULT) `uvm_field_int(prot,UVM_HEX)
    `uvm_field_enum(htrans_e,trans,UVM_DEFAULT) `uvm_field_int(rdata,UVM_HEX|UVM_NOCOMPARE)
    `uvm_field_int(resp,UVM_NOCOMPARE) `uvm_field_int(wait_cycles,UVM_NOCOMPARE)
  `uvm_object_utils_end
  function new(string name="ahb_item");super.new(name);endfunction
endclass

