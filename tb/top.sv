`timescale 1ns/1ps
module top;import uvm_pkg::*;import ahb_pkg::*;logic HCLK=0;always#5ns HCLK=~HCLK;
  logic[31:0]control_o,status_o,scratch_o;ahb_if#(AHB_AW,AHB_DW)bus(HCLK);
  ahb_lite_peripheral dut(.HCLK,.HRESETn(bus.HRESETn),.HSEL(bus.HSEL),.HREADY(bus.HREADY),
    .HWRITE(bus.HWRITE),.HADDR(bus.HADDR),.HTRANS(bus.HTRANS),.HSIZE(bus.HSIZE),
    .HBURST(bus.HBURST),.HPROT(bus.HPROT),.HWDATA(bus.HWDATA),.status_set_i(bus.status_set_i),
    .HRDATA(bus.HRDATA),.HREADYOUT(bus.HREADYOUT),.HRESP(bus.HRESP),.control_o,.status_o,.scratch_o);
  ahb_assertions sva(.HCLK,.HRESETn(bus.HRESETn),.HSEL(bus.HSEL),.HREADY(bus.HREADY),
    .HREADYOUT(bus.HREADYOUT),.HRESP(bus.HRESP),.HWRITE(bus.HWRITE),.HADDR(bus.HADDR),
    .HTRANS(bus.HTRANS),.HSIZE(bus.HSIZE),.HWDATA(bus.HWDATA));
  initial begin bus.HRESETn=0;bus.drive_idle();
    uvm_config_db#(virtual ahb_if#(AHB_AW,AHB_DW).DRIVER)::set(null,"uvm_test_top","drv_vif",bus);
    uvm_config_db#(virtual ahb_if#(AHB_AW,AHB_DW).MONITOR)::set(null,"uvm_test_top","mon_vif",bus);
    uvm_config_db#(virtual ahb_if#(AHB_AW,AHB_DW).CONTROL)::set(null,"uvm_test_top","ctrl_vif",bus);
    fork bus.apply_reset(4);join_none run_test();end
endmodule

