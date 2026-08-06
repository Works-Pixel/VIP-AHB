class ahb_agent extends uvm_agent;
  `uvm_component_utils(ahb_agent) ahb_config cfg;ahb_sequencer sequencer;
  ahb_driver driver;ahb_monitor monitor;
  function new(string n,uvm_component p);super.new(n,p);endfunction
  function void build_phase(uvm_phase phase);
    if(!uvm_config_db#(ahb_config)::get(this,"","cfg",cfg))`uvm_fatal("NOCFG","AHB config missing")
    uvm_config_db#(ahb_config)::set(this,"*","cfg",cfg);
    monitor=ahb_monitor::type_id::create("monitor",this);
    if(cfg.is_active==UVM_ACTIVE)begin sequencer=ahb_sequencer::type_id::create("sequencer",this);
      driver=ahb_driver::type_id::create("driver",this);end
  endfunction
  function void connect_phase(uvm_phase phase);
    if(cfg.is_active==UVM_ACTIVE)driver.seq_item_port.connect(sequencer.seq_item_export);
  endfunction
endclass

