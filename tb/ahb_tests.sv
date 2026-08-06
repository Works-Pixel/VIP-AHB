class ahb_base_test extends uvm_test;
  `uvm_component_utils(ahb_base_test) ahb_config cfg;ahb_env env;
  function new(string n,uvm_component p);super.new(n,p);endfunction
  function void build_phase(uvm_phase phase);cfg=ahb_config::type_id::create("cfg");
    if(!uvm_config_db#(virtual ahb_if#(AHB_AW,AHB_DW).DRIVER)::get(this,"","drv_vif",cfg.drv_vif))`uvm_fatal("NOVIF","DRIVER missing")
    if(!uvm_config_db#(virtual ahb_if#(AHB_AW,AHB_DW).MONITOR)::get(this,"","mon_vif",cfg.mon_vif))`uvm_fatal("NOVIF","MONITOR missing")
    if(!uvm_config_db#(virtual ahb_if#(AHB_AW,AHB_DW).CONTROL)::get(this,"","ctrl_vif",cfg.ctrl_vif))`uvm_fatal("NOVIF","CONTROL missing")
    uvm_config_db#(ahb_config)::set(this,"env","cfg",cfg);env=ahb_env::type_id::create("env",this);endfunction
  function void end_of_elaboration_phase(uvm_phase phase);uvm_top.print_topology();endfunction
endclass
`define AHB_SEQ_TEST(TEST,SEQ) \
class TEST extends ahb_base_test; `uvm_component_utils(TEST) \
function new(string n,uvm_component p);super.new(n,p);endfunction \
task run_phase(uvm_phase phase);SEQ seq=SEQ::type_id::create("seq"); \
phase.raise_objection(this);seq.start(env.agent.sequencer);phase.drop_objection(this);endtask endclass
`AHB_SEQ_TEST(ahb_smoke_test,ahb_smoke_sequence)
`AHB_SEQ_TEST(ahb_random_test,ahb_random_sequence)
`AHB_SEQ_TEST(ahb_error_test,ahb_error_sequence)
`AHB_SEQ_TEST(ahb_corner_test,ahb_corner_sequence)
`AHB_SEQ_TEST(ahb_stress_test,ahb_stress_sequence)

class ahb_reset_test extends ahb_base_test;
  `uvm_component_utils(ahb_reset_test) function new(string n,uvm_component p);super.new(n,p);endfunction
  task run_phase(uvm_phase phase);ahb_smoke_sequence seq;phase.raise_objection(this);
    cfg.ctrl_vif.apply_reset(4);env.scoreboard.reset_model();env.ral.reset();
    seq=ahb_smoke_sequence::type_id::create("seq");seq.start(env.agent.sequencer);phase.drop_objection(this);endtask
endclass
class ahb_hw_status_test extends ahb_base_test;
  `uvm_component_utils(ahb_hw_status_test) function new(string n,uvm_component p);super.new(n,p);endfunction
  task run_phase(uvm_phase phase);ahb_base_sequence seq=ahb_base_sequence::type_id::create("seq");
    phase.raise_objection(this);env.scoreboard.predict_status_set(32'hA5);
    cfg.ctrl_vif.pulse_status(32'hA5,1);seq.send(0,8);phase.drop_objection(this);endtask
endclass
class ahb_ral_test extends ahb_base_test;
  `uvm_component_utils(ahb_ral_test) function new(string n,uvm_component p);super.new(n,p);endfunction
  task run_phase(uvm_phase phase);uvm_status_e st;uvm_reg_data_t d;phase.raise_objection(this);
    env.ral.control.write(st,32'hCAFE_BABE);env.ral.control.read(st,d);
    if(st!=UVM_IS_OK||d!==32'hCAFE_BABE)`uvm_error("RAL",$sformatf("control=%h",d))
    env.ral.id.read(st,d);if(st!=UVM_IS_OK||d!==32'h4148_4234)`uvm_error("RAL",$sformatf("id=%h",d))
    phase.drop_objection(this);endtask
endclass
class ahb_performance_test extends ahb_base_test;
  `uvm_component_utils(ahb_performance_test) function new(string n,uvm_component p);super.new(n,p);endfunction
  task run_phase(uvm_phase phase);ahb_random_sequence seq=ahb_random_sequence::type_id::create("seq");time t;
    seq.count=1000;phase.raise_objection(this);t=$time;seq.start(env.agent.sequencer);
    `uvm_info("PERF",$sformatf("1000 transfers in %0t",$time-t),UVM_LOW)
    phase.drop_objection(this);endtask
endclass
