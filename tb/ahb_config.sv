class ahb_config extends uvm_object;
  `uvm_object_utils(ahb_config)
  virtual ahb_if#(AHB_AW,AHB_DW).DRIVER drv_vif;
  virtual ahb_if#(AHB_AW,AHB_DW).MONITOR mon_vif;
  virtual ahb_if#(AHB_AW,AHB_DW).CONTROL ctrl_vif;
  uvm_active_passive_enum is_active=UVM_ACTIVE;
  int unsigned timeout_cycles=64;bit checks_enable=1,coverage_enable=1;
  function new(string name="ahb_config");super.new(name);endfunction
endclass

