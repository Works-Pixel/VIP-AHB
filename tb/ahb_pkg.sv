`timescale 1ns/1ps
package ahb_pkg;
  import uvm_pkg::*; `include "uvm_macros.svh"
  parameter int AHB_AW=16,AHB_DW=32;
  typedef enum bit[1:0]{IDLE_T=0,BUSY_T=1,NONSEQ_T=2,SEQ_T=3} htrans_e;
  typedef enum bit[2:0]{SINGLE=0,INCR=1,WRAP4=2,INCR4=3,WRAP8=4,INCR8=5,WRAP16=6,INCR16=7} hburst_e;
  `include "ahb_item.sv"
  `include "ahb_config.sv"
  `include "ahb_sequencer.sv"
  `include "ahb_driver.sv"
  `include "ahb_monitor.sv"
  `include "ahb_agent.sv"
  `include "ahb_scoreboard.sv"
  `include "ahb_coverage.sv"
  `include "ahb_reg_model.sv"
  `include "ahb_env.sv"
  `include "ahb_sequences.sv"
  `include "ahb_tests.sv"
endpackage

