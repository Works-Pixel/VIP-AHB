class ahb_monitor extends uvm_monitor;
  `uvm_component_utils(ahb_monitor) ahb_config cfg;
  uvm_analysis_port#(ahb_item)ap;ahb_item pending;int unsigned waits;
  function new(string n,uvm_component p);super.new(n,p);ap=new("ap",this);endfunction
  function void build_phase(uvm_phase phase);
    if(!uvm_config_db#(ahb_config)::get(this,"","cfg",cfg))`uvm_fatal("NOCFG","AHB config missing")
  endfunction
  task run_phase(uvm_phase phase);
    forever begin
      @(cfg.mon_vif.mon_cb);
      if(!cfg.mon_vif.mon_cb.HRESETn)begin pending=null;waits=0;continue;end
      if(pending!=null&&!cfg.mon_vif.mon_cb.HREADY)waits++;
      if(pending!=null&&cfg.mon_vif.mon_cb.HREADY)begin
        pending.data=cfg.mon_vif.mon_cb.HWDATA;pending.rdata=cfg.mon_vif.mon_cb.HRDATA;
        pending.resp=cfg.mon_vif.mon_cb.HRESP;pending.wait_cycles=waits;
        ap.write(pending);pending=null;waits=0;
      end
      if(cfg.mon_vif.mon_cb.HSEL&&cfg.mon_vif.mon_cb.HTRANS[1]&&cfg.mon_vif.mon_cb.HREADY)begin
        pending=ahb_item::type_id::create("pending");
        pending.addr=cfg.mon_vif.mon_cb.HADDR;pending.write=cfg.mon_vif.mon_cb.HWRITE;
        pending.size=cfg.mon_vif.mon_cb.HSIZE;pending.burst=hburst_e'(cfg.mon_vif.mon_cb.HBURST);
        pending.prot=cfg.mon_vif.mon_cb.HPROT;pending.trans=htrans_e'(cfg.mon_vif.mon_cb.HTRANS);
      end
    end
  endtask
endclass

