package SPI_test_pckg ; 
import uvm_pkg ::*;
import SPI_env_package :: * ; 
import SPI_config_pkg :: * ; 
import SPI_main_seq_pkg ::* ;
import SPI_rst_seq_pkg ::* ;
import SPI_env_package :: * ;
import SPI_sqr_pkg :: * ;
import SPI_agent_pkg :: * ;
`include "uvm_macros.svh"
class SPI_test extends uvm_test  ;
    `uvm_component_utils (SPI_test)

    SPI_config SPI_config_obj_test ; 
    SPI_env env ;
    SPI_main_seq main_seq ; 
    SPI_rst_seq rst_seq ; 

    function new (string name = "SPI_test" , uvm_component parent = null ) ;
        super.new (name , parent ) ; 
    endfunction

    function void build_phase (uvm_phase phase ) ;
        super.build_phase (phase) ; 
        env = SPI_env :: type_id :: create ("env" , this ) ;
        main_seq = SPI_main_seq :: type_id :: create ("main_seq" ) ;
        rst_seq = SPI_rst_seq :: type_id :: create ("rst_seq" ) ;
        SPI_config_obj_test = SPI_config :: type_id :: create ("SPI_config_obj_test"   ) ; 
        uvm_config_db #(virtual SPI_if) :: get (this , "" , "IF" ,SPI_config_obj_test.SPI_config_vif) ; 
        uvm_config_db #(SPI_config) :: set (this , "*" , "SPI_if" , SPI_config_obj_test) ; 
    endfunction

    task run_phase (uvm_phase phase ) ; 
        super.run_phase (phase ) ; 
        phase.raise_objection (this) ;
        `uvm_info ("TEST CHECK" , "Inside the SPI test" , UVM_MEDIUM) 
        rst_seq.start(env.agent.sqr) ; 
        main_seq.start(env.agent.sqr) ; 
        phase.drop_objection (this) ; 
    endtask 
endclass

endpackage