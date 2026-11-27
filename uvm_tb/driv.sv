package SPI_driver_pkg ; 
import uvm_pkg :: * ; 
import SPI_seq_item_pkg :: * ; 
`include "uvm_macros.svh"
class SPI_driv extends uvm_driver # (SPI_seq_item); 
    `uvm_component_utils (SPI_driv)

    virtual SPI_if SPI_driver_vif ; 
    SPI_seq_item seq_item ; 

    function new (string name = "SPI_driv" , uvm_component parent = null ) ; 
        super.new (name ,parent) ; 
    endfunction

    function void build_phase (uvm_phase phase ) ; 
        super.build_phase (phase) ; 
    endfunction 

    task run_phase (uvm_phase phase ) ; 
        super.run_phase (phase ) ; 
        forever begin 
            seq_item = SPI_seq_item :: type_id :: create ("seq_item") ; 
            seq_item_port.get_next_item (seq_item ) ; 

            SPI_driver_vif.rst_n = seq_item.rst_n ; 
            SPI_driver_vif.SS_n = seq_item.SS_n ; 
            SPI_driver_vif.tx_valid = seq_item.tx_valid ; 
            SPI_driver_vif.tx_data = seq_item.tx_data ; 
            SPI_driver_vif.MOSI = seq_item.MOSI ; 
            @ (negedge SPI_driver_vif.clk ) ; 

            seq_item_port.item_done () ; 
        end
    endtask 
endclass
endpackage 