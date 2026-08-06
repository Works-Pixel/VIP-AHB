class ahb_reg32 extends uvm_reg;
  `uvm_object_utils(ahb_reg32) uvm_reg_field value;string policy="RW";bit[31:0]rst;
  function new(string n="ahb_reg32");super.new(n,32,UVM_NO_COVERAGE);endfunction
  function void build();value=uvm_reg_field::type_id::create("value");
    value.configure(this,32,0,policy,0,rst,1,1,0);endfunction
endclass
class ahb_reg_block extends uvm_reg_block;
  `uvm_object_utils(ahb_reg_block) ahb_reg32 id,control,status,scratch;uvm_reg_map map;
  function new(string n="ahb_reg_block");super.new(n,UVM_NO_COVERAGE);endfunction
  function void build();
    id=ahb_reg32::type_id::create("id");id.policy="RO";id.rst=32'h4148_4234;id.configure(this);id.build();
    control=ahb_reg32::type_id::create("control");control.rst=1;control.configure(this);control.build();
    status=ahb_reg32::type_id::create("status");status.policy="W1C";status.configure(this);status.build();
    scratch=ahb_reg32::type_id::create("scratch");scratch.configure(this);scratch.build();
    map=create_map("map",0,4,UVM_LITTLE_ENDIAN,1);map.add_reg(id,0,"RO");
    map.add_reg(control,4,"RW");map.add_reg(status,8,"RW");map.add_reg(scratch,12,"RW");
    lock_model();reset();endfunction
endclass
class ahb_reg_adapter extends uvm_reg_adapter;
  `uvm_object_utils(ahb_reg_adapter)
  function new(string n="ahb_reg_adapter");super.new(n);provides_responses=0;supports_byte_enable=0;endfunction
  function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
    ahb_item t=ahb_item::type_id::create("t");t.write=rw.kind==UVM_WRITE;
    t.addr=rw.addr;t.data=rw.data;t.size=2;t.burst=SINGLE;t.trans=NONSEQ_T;return t;endfunction
  function void bus2reg(uvm_sequence_item b,ref uvm_reg_bus_op rw);ahb_item t;
    if(!$cast(t,b))begin rw.status=UVM_NOT_OK;return;end rw.kind=t.write?UVM_WRITE:UVM_READ;
    rw.addr=t.addr;rw.data=t.write?t.data:t.rdata;rw.status=t.resp?UVM_NOT_OK:UVM_IS_OK;endfunction
endclass

