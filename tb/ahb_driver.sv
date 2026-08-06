class ahb_driver extends uvm_driver#(ahb_item);
  `uvm_component_utils(ahb_driver) ahb_config cfg;
  function new(string n,uvm_component p);super.new(n,p);endfunction
  function void build_phase(uvm_phase phase);
    if(!uvm_config_db#(ahb_config)::get(this,"","cfg",cfg))`uvm_fatal("NOCFG","AHB config missing")
  endfunction
  task idle();
    cfg.drv_vif.drv_cb.HSEL<=0;cfg.drv_vif.drv_cb.HTRANS<=IDLE_T;
    cfg.drv_vif.drv_cb.HWRITE<=0;cfg.drv_vif.drv_cb.HADDR<='0;
    cfg.drv_vif.drv_cb.HSIZE<=2;cfg.drv_vif.drv_cb.HBURST<=SINGLE;
    cfg.drv_vif.drv_cb.HPROT<=0;cfg.drv_vif.drv_cb.HWDATA<=0;
  endtask
  task run_phase(uvm_phase phase);
    idle();wait(cfg.drv_vif.drv_cb.HRESETn===1);
    forever begin seq_item_port.get_next_item(req);drive(req);seq_item_port.item_done();end
  endtask
  task drive(ahb_item tr);
    int unsigned cycles=0;
    @(cfg.drv_vif.drv_cb);
    cfg.drv_vif.drv_cb.HSEL<=1;cfg.drv_vif.drv_cb.HTRANS<=tr.trans;
    cfg.drv_vif.drv_cb.HADDR<=tr.addr;cfg.drv_vif.drv_cb.HWRITE<=tr.write;
    cfg.drv_vif.drv_cb.HSIZE<=tr.size;cfg.drv_vif.drv_cb.HBURST<=tr.burst;
    cfg.drv_vif.drv_cb.HPROT<=tr.prot;
    do @(cfg.drv_vif.drv_cb); while(!cfg.drv_vif.drv_cb.HREADY);
    cfg.drv_vif.drv_cb.HSEL<=0;cfg.drv_vif.drv_cb.HTRANS<=IDLE_T;
    cfg.drv_vif.drv_cb.HWDATA<=tr.data;
    do begin
      @(cfg.drv_vif.drv_cb);cycles++;
      if(cycles>cfg.timeout_cycles)`uvm_fatal("TIMEOUT",$sformatf("addr=%h",tr.addr))
    end while(!cfg.drv_vif.drv_cb.HREADY);
    tr.rdata=cfg.drv_vif.drv_cb.HRDATA;tr.resp=cfg.drv_vif.drv_cb.HRESP;
    tr.wait_cycles=cycles-1;cfg.drv_vif.drv_cb.HWDATA<=0;
  endtask
endclass

