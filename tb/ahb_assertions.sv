`timescale 1ns/1ps
module ahb_assertions(input logic HCLK,HRESETn,HSEL,HREADY,HREADYOUT,HRESP,HWRITE,
  input logic[15:0]HADDR,input logic[1:0]HTRANS,input logic[2:0]HSIZE,
  input logic[31:0]HWDATA);
  property p_control_stable_on_wait;
    @(posedge HCLK) disable iff(!HRESETn)
      HSEL&&HTRANS[1]&&!HREADY |=> $stable({HSEL,HADDR,HTRANS,HWRITE,HSIZE});
  endproperty
  property p_error_response;
    @(posedge HCLK) disable iff(!HRESETn) HRESP&&HREADYOUT |-> HREADY;
  endproperty
  property p_error_two_cycle;
    @(posedge HCLK) disable iff(!HRESETn) HRESP&&!HREADYOUT |=> HRESP&&HREADYOUT;
  endproperty
  a_stable:assert property(p_control_stable_on_wait);
  a_error_completion:assert property(p_error_response);
  a_error_two_cycle:assert property(p_error_two_cycle);
  c_write_wait:cover property(@(posedge HCLK) HWRITE&&!HREADY ##1 !HREADY ##1 HREADY);
endmodule
