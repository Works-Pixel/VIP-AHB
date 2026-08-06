class ahb_coverage extends uvm_subscriber#(ahb_item);
  `uvm_component_utils(ahb_coverage) ahb_item s;
  covergroup cg;option.per_instance=1;
    op:coverpoint s.write{bins read={0};bins write={1};}
    addr:coverpoint s.addr{bins regs[]={0,4,8,12};bins bad={[16:65535]};}
    size:coverpoint s.size{bins byte={0};bins half={1};bins word={2};bins unsupported={[3:7]};}
    burst:coverpoint s.burst;
    trans:coverpoint s.trans{bins nonseq={NONSEQ_T};}
    resp:coverpoint s.resp{bins okay={0};bins error={1};}
    waits:coverpoint s.wait_cycles{bins zero={0};bins one={1};bins many={[2:63]};}
    op_x_size:cross op,size;op_x_resp:cross op,resp;
  endgroup
  function new(string n,uvm_component p);super.new(n,p);cg=new();endfunction
  function void write(ahb_item t);s=t;cg.sample();endfunction
  function void report_phase(uvm_phase phase);`uvm_info("COVERAGE",$sformatf("%0.2f%%",cg.get_inst_coverage()),UVM_LOW)endfunction
endclass
