package SPI_agent_pkg ; 
import uvm_pkg :: * ; 
`include "uvm_macros.svh"
import SPI_seq_item_pkg :: * ; 
import SPI_sqr_pkg :: * ; 
import SPI_driver_pkg :: * ; 
import SPI_config_pkg ::* ;
import SPI_monitor_pkg :: * ; 
class SPI_agent extends uvm_agent ; 
    `uvm_component_utils (SPI_agent) 
    
    SPI_seq_item seq_item ; 
    SPI_sqr sqr ; 
    SPI_driv driv ; 
    SPI_monitor mon ; 
    uvm_analysis_port # (SPI_seq_item ) agent_ap ; 
    SPI_config confg ; 

    function new (string name = "SPI_agent" , uvm_component parent = null) ; 
        super.new (name , parent ) ;
    endfunction

    function void build_phase (uvm_phase phase ) ; 
        super.build_phase (phase) ; 
        sqr = SPI_sqr :: type_id :: create ("sqr" , this) ; 
        driv = SPI_driv :: type_id :: create ("driv" , this) ; 
        mon = SPI_monitor :: type_id :: create ("mon" , this) ; 
        agent_ap = new ("agent_ap", this ) ; 
        uvm_config_db # (SPI_config) :: get (this ,"" , "SPI_if" , confg ) ; 
    endfunction

    function void connect_phase (uvm_phase phase ) ; 
        super.connect_phase (phase) ; 
        driv.SPI_driver_vif = confg.SPI_config_vif ; 
        mon.vif = confg.SPI_config_vif  ; 
        mon.mon_ap.connect (agent_ap) ; 
        driv.seq_item_port.connect(sqr.seq_item_export ) ;
    endfunction

endclass
endpackage