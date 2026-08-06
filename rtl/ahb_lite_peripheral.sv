`timescale 1ns/1ps
// AHB-Lite 32-bit slave RTL.
module ahb_lite_peripheral #(
  parameter int unsigned ADDR_WIDTH=16,
  parameter int unsigned DATA_WIDTH=32,
  parameter int unsigned WAIT_STATES=1,
  parameter logic [ADDR_WIDTH-1:0] BASE_ADDR='0
) (
  input logic HCLK,HRESETn,HSEL,HREADY,HWRITE,
  input logic [ADDR_WIDTH-1:0] HADDR,
  input logic [1:0] HTRANS,
  input logic [2:0] HSIZE,HBURST,
  input logic [3:0] HPROT,
  input logic [DATA_WIDTH-1:0] HWDATA,
  input logic [DATA_WIDTH-1:0] status_set_i,
  output logic [DATA_WIDTH-1:0] HRDATA,
  output logic HREADYOUT,HRESP,
  output logic [DATA_WIDTH-1:0] control_o,status_o,scratch_o
);
  localparam int unsigned WAIT_W=WAIT_STATES>0?$clog2(WAIT_STATES+1):1;
  localparam logic [31:0] ID_VALUE=32'h4148_4234;
  typedef enum logic [2:0] {IDLE,WAIT_DATA,RESP,ERR1,ERR2} state_e;
  state_e state_q,state_d;
  logic [WAIT_W-1:0] wait_q,wait_d;
  logic write_q,error_q;
  logic [1:0] index_q,addr_lsb_q;
  logic [2:0] size_q;
  logic [31:0] rdata_q,control_q,status_q,scratch_q,write_mask;
  logic address_accept,address_valid,address_error;
  logic [ADDR_WIDTH-1:0] offset;

  assign address_valid=HSEL&&HTRANS[1];
  assign address_accept=HREADY&&HREADYOUT&&address_valid;
  assign offset=(HADDR>=BASE_ADDR)?HADDR-BASE_ADDR:'0;
  assign address_error=(HADDR<BASE_ADDR)||(offset>=16)||(HSIZE>3'd2)||
    ((HSIZE==3'd1)&&HADDR[0])||((HSIZE==3'd2)&&(HADDR[1:0]!=0));

  always_comb begin
    unique case (HADDR[3:2])
      2'd0: HRDATA=ID_VALUE;
      2'd1: HRDATA=control_q;
      2'd2: HRDATA=status_q;
      2'd3: HRDATA=scratch_q;
      default: HRDATA='0;
    endcase
    if (state_q!=IDLE) HRDATA=rdata_q;
  end

  always_comb begin
    write_mask='0;
    unique case (size_q)
      3'd0: write_mask[addr_lsb_q*8 +: 8]=8'hFF;
      3'd1: write_mask[{addr_lsb_q[1],4'b0000} +: 16]=16'hFFFF;
      3'd2: write_mask='1;
      default: write_mask='0;
    endcase
  end

  always_comb begin
    state_d=state_q; wait_d=wait_q; HREADYOUT=1; HRESP=0;
    unique case(state_q)
      IDLE: if(address_accept) begin
        wait_d=WAIT_W'(WAIT_STATES);
        if(WAIT_STATES>0) state_d=WAIT_DATA;
        else state_d=address_error?ERR1:RESP;
      end
      WAIT_DATA: begin
        HREADYOUT=0;
        if(wait_q>1) wait_d=wait_q-1'b1;
        else begin wait_d='0; state_d=error_q?ERR1:RESP; end
      end
      RESP: begin
        if(address_accept) begin
          wait_d=WAIT_W'(WAIT_STATES);
          if(WAIT_STATES>0) state_d=WAIT_DATA;
          else state_d=address_error?ERR1:RESP;
        end else state_d=IDLE;
      end
      ERR1: begin HREADYOUT=0; HRESP=1; state_d=ERR2; end
      ERR2: begin
        HRESP=1;
        if(address_accept) begin
          wait_d=WAIT_W'(WAIT_STATES);
          if(WAIT_STATES>0) state_d=WAIT_DATA;
          else state_d=address_error?ERR1:RESP;
        end else state_d=IDLE;
      end
      default: state_d=IDLE;
    endcase
  end

  always_ff @(posedge HCLK or negedge HRESETn) begin
    if(!HRESETn) begin
      state_q<=IDLE; wait_q<='0; write_q<=0; error_q<=0; index_q<='0;
      addr_lsb_q<='0; size_q<=3'd2; rdata_q<='0;
      control_q<=32'h1; status_q<='0; scratch_q<='0;
    end else begin
      state_q<=state_d; wait_q<=wait_d; status_q<=status_q|status_set_i;
      if(address_accept) begin
        write_q<=HWRITE; error_q<=address_error; index_q<=HADDR[3:2];
        addr_lsb_q<=HADDR[1:0]; size_q<=HSIZE;
        unique case(HADDR[3:2])
          0:rdata_q<=ID_VALUE; 1:rdata_q<=control_q;
          2:rdata_q<=status_q; 3:rdata_q<=scratch_q;
        endcase
      end
      if(state_q==RESP&&write_q&&!error_q) begin
        unique case(index_q)
          1:control_q<=(control_q&~write_mask)|(HWDATA&write_mask);
          2:status_q<=(status_q&~(HWDATA&write_mask))|status_set_i;
          3:scratch_q<=(scratch_q&~write_mask)|(HWDATA&write_mask);
          default:;
        endcase
      end
    end
  end
  assign control_o=control_q; assign status_o=status_q; assign scratch_o=scratch_q;
  logic unused; assign unused=^{HBURST,HPROT};
  initial if(DATA_WIDTH!=32) $error("Reference DUT supports DATA_WIDTH=32");
endmodule
