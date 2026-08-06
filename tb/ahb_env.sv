class ahb_env extends uvm_env;
  `uvm_component_utils(ahb_env) ahb_config cfg;ahb_agent agent;ahb_scoreboard scoreboard;
  ahb_coverage coverage;ahb_reg_block ral;ahb_reg_adapter adapter;uvm_reg_predictor#(ahb_item)predictor;
  function new(string n,uvm_component p);super.new(n,p);endfunction
  function void build_phase(uvm_phase phase);
    if(!uvm_config_db#(ahb_config)::get(this,"","cfg",cfg))`uvm_fatal("NOCFG","AHB config missing")
    uvm_config_db#(ahb_config)::set(this,"agent*","cfg",cfg);agent=ahb_agent::type_id::create("agent",this);
    if(cfg.checks_enable)scoreboard=ahb_scoreboard::type_id::create("scoreboard",this);
    if(cfg.coverage_enable)coverage=ahb_coverage::type_id::create("coverage",this);
    ral=ahb_reg_block::type_id::create("ral");ral.build();adapter=ahb_reg_adapter::type_id::create("adapter");
    predictor=uvm_reg_predictor#(ahb_item)::type_id::create("predictor",this);
  endfunction
  function void connect_phase(uvm_phase phase);
    if(cfg.checks_enable)agent.monitor.ap.connect(scoreboard.analysis_export);
    if(cfg.coverage_enable)agent.monitor.ap.connect(coverage.analysis_export);
    if(cfg.is_active==UVM_ACTIVE)ral.map.set_sequencer(agent.sequencer,adapter);
    predictor.map=ral.map;predictor.adapter=adapter;agent.monitor.ap.connect(predictor.bus_in);
  endfunction
endclass

