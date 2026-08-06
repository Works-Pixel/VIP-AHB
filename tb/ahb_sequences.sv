class ahb_base_sequence extends uvm_sequence#(ahb_item);
  `uvm_object_utils(ahb_base_sequence) function new(string n="ahb_base_sequence");super.new(n);endfunction
  task send(bit wr,bit[15:0]a,bit[31:0]d=0,bit[2:0]sz=2,hburst_e b=SINGLE,htrans_e tr=NONSEQ_T);
    ahb_item t=ahb_item::type_id::create("t");start_item(t);t.write=wr;t.addr=a;t.data=d;
    t.size=sz;t.burst=b;t.trans=tr;t.prot=0;finish_item(t);endtask
endclass
class ahb_smoke_sequence extends ahb_base_sequence;
  `uvm_object_utils(ahb_smoke_sequence) function new(string n="ahb_smoke_sequence");super.new(n);endfunction
  task body();send(0,0);send(1,4,32'hA5A55A5A);send(0,4);send(1,12,32'h12345678);send(0,12);endtask
endclass
class ahb_random_sequence extends ahb_base_sequence;
  `uvm_object_utils(ahb_random_sequence) rand int unsigned count=500;
  function new(string n="ahb_random_sequence");super.new(n);endfunction
  task body();repeat(count)begin ahb_item t=ahb_item::type_id::create("t");start_item(t);
    if(!t.randomize())`uvm_fatal("RAND","AHB item randomize failed") finish_item(t);end endtask
endclass
class ahb_error_sequence extends ahb_base_sequence;
  `uvm_object_utils(ahb_error_sequence) function new(string n="ahb_error_sequence");super.new(n);endfunction
  task body();send(0,16'h10);send(1,16'hFFFC,32'hDEADBEEF);send(0,2,0,2);send(1,1,32'hFF,1);send(0,0,0,3);endtask
endclass
class ahb_corner_sequence extends ahb_base_sequence;
  `uvm_object_utils(ahb_corner_sequence) function new(string n="ahb_corner_sequence");super.new(n);endfunction
  task body();
    send(1,0,32'hDEADBEEF);send(0,0);
    for(int lane=0;lane<4;lane++)send(1,16'(12+lane),32'h89ABCDEF,0);
    send(0,12,0,2);
    send(1,12,32'h01234567,1);send(1,14,32'h89ABCDEF,1);send(0,12,0,2);
    send(1,12,32'h76543210,2);send(0,12,0,2);
    send(1,8,32'hFFFF_FFFF);send(0,8);
  endtask
endclass
class ahb_stress_sequence extends ahb_random_sequence;
  `uvm_object_utils(ahb_stress_sequence) function new(string n="ahb_stress_sequence");super.new(n);count=5000;endfunction
endclass
