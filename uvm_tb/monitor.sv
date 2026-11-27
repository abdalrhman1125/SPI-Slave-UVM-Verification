package SPI_monitor_pkg ; 
import SPI_seq_item_pkg:: * ; 
import uvm_pkg :: * ; 
`include "uvm_macros.svh"
class SPI_monitor extends uvm_monitor ; 
`uvm_component_utils (SPI_monitor) 

virtual SPI_if vif ; 
SPI_seq_item seq_item ; 
uvm_analysis_port #(SPI_seq_item) mon_ap ; 

function new (string name = "SPI_monitor" , uvm_component parent = null ) ;
    super.new (name , parent) ; 
endfunction

function void build_phase (uvm_phase phase) ; 
    super.build_phase (phase) ; 
    mon_ap = new ("mon_ap" , this );  
endfunction

task run_phase (uvm_phase phase ) ; 
    super.run_phase (phase) ;
    seq_item = SPI_seq_item :: type_id :: create ("seq_item") ; 
    forever begin 
         @ (negedge vif.clk) ; 
        seq_item.MOSI = vif.MOSI ;  
        seq_item.rst_n = vif.rst_n ;  
        seq_item.SS_n = vif.SS_n ; 
        seq_item.tx_valid = vif.tx_valid ; 
        seq_item.tx_data = vif.tx_data ; 
        seq_item.rx_data = vif.rx_data ; 
        seq_item.rx_valid = vif.rx_valid ; 
        seq_item.MISO = vif.MISO ; 
        seq_item.rx_valid_ref = vif.rx_valid_ref ; 
        seq_item.MISO_ref = vif.MISO_ref ; 
        seq_item.rx_data_ref = vif.rx_data_ref  ; 
        mon_ap.write(seq_item) ; 
    end
endtask

endclass
endpackage