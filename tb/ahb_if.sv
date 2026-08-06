`timescale 1ns/1ps
interface ahb_if #(int AW=16,DW=32)(input logic HCLK);
  logic HRESETn,HSEL,HREADY,HWRITE,HREADYOUT,HRESP;
  logic [AW-1:0] HADDR;
  logic [1:0] HTRANS;
  logic [2:0] HSIZE,HBURST;
  logic [3:0] HPROT;
  logic [DW-1:0] HWDATA,HRDATA,status_set_i;
  assign HREADY=HREADYOUT;

  clocking drv_cb @(posedge HCLK);
    default input #1step output #1step;
    output HSEL,HADDR,HTRANS,HWRITE,HSIZE,HBURST,HPROT,HWDATA;
    input HREADY,HREADYOUT,HRESP,HRDATA,HRESETn;
  endclocking
  clocking mon_cb @(posedge HCLK);
    default input #1step;
    input HRESETn,HSEL,HREADY,HADDR,HTRANS,HWRITE,HSIZE,HBURST,HPROT;
    input HWDATA,HRDATA,HREADYOUT,HRESP;
  endclocking
  task automatic drive_idle();
    HSEL=0;HADDR='0;HTRANS=0;HWRITE=0;HSIZE=2;HBURST=0;HPROT=0;HWDATA=0;
    status_set_i=0;
  endtask
  task automatic apply_reset(int unsigned cycles=4);
    HRESETn=0;drive_idle();repeat(cycles)@(posedge HCLK);HRESETn=1;repeat(2)@(posedge HCLK);
  endtask
  task automatic pulse_status(logic[DW-1:0] value,int unsigned cycles=1);
    @(negedge HCLK);status_set_i=value;repeat(cycles)@(posedge HCLK);
    @(negedge HCLK);status_set_i='0;
  endtask
  modport DRIVER(clocking drv_cb);
  modport MONITOR(clocking mon_cb);
  modport CONTROL(input HCLK,HRESETn,import task apply_reset,import task pulse_status);
  modport DUT(input HRESETn,HSEL,HREADY,HADDR,HTRANS,HWRITE,HSIZE,HBURST,HPROT,
    HWDATA,status_set_i,output HRDATA,HREADYOUT,HRESP);
endinterface

