class ahb_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(ahb_scoreboard)
  uvm_analysis_imp#(ahb_item,ahb_scoreboard)analysis_export;
  bit[31:0]model[0:3];int unsigned checked,errors;
  function new(string n,uvm_component p);super.new(n,p);analysis_export=new("analysis_export",this);endfunction
  function void build_phase(uvm_phase phase);reset_model();endfunction
  function void reset_model();model[0]=32'h4148_4234;model[1]=1;model[2]=0;model[3]=0;endfunction
  function void predict_status_set(bit[31:0]v);model[2]|=v;endfunction
  function automatic bit[31:0]mask(ahb_item t);
    case(t.size)0:return 32'hFF<<(t.addr[1:0]*8);1:return 32'hFFFF<<(t.addr[1]*16);
      2:return 32'hFFFF_FFFF;default:return 0;endcase
  endfunction
  function void write(ahb_item t);
    bit exp_err;bit[1:0]idx;bit[31:0]m;
    exp_err=(t.addr>=16'h10)||(t.size>2)||((t.size==1)&&t.addr[0])||
      ((t.size==2)&&(t.addr[1:0]!=0));idx=t.addr[3:2];m=mask(t);checked++;
    if(t.resp!==exp_err)begin errors++;`uvm_error("HRESP",$sformatf("addr=%h exp=%0b got=%0b",t.addr,exp_err,t.resp))end
    if(exp_err)return;
    if(t.write)case(idx)0:;1:model[1]=(model[1]&~m)|(t.data&m);
      2:model[2]&=~(t.data&m);3:model[3]=(model[3]&~m)|(t.data&m);endcase
    else if(t.rdata!==model[idx])begin errors++;`uvm_error("HRDATA",$sformatf("addr=%h exp=%h got=%h",t.addr,model[idx],t.rdata))end
  endfunction
  function void report_phase(uvm_phase phase);
    `uvm_info("SCOREBOARD",$sformatf("checked=%0d errors=%0d",checked,errors),UVM_LOW)
    if(!checked)`uvm_error("EMPTY","No transaction checked")
  endfunction
endclass

