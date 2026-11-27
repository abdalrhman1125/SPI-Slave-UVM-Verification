package SPI_cov_pkg ; 
import uvm_pkg :: * ; 
import SPI_seq_item_pkg :: * ; 
`include "uvm_macros.svh"

class  SPI_cov extends uvm_component ; 
`uvm_component_utils (SPI_cov) ;

uvm_analysis_export #(SPI_seq_item ) cov_export ; 
uvm_tlm_analysis_fifo # (SPI_seq_item ) cov_fifo ; 
SPI_seq_item seq_item ; 

function void build_phase (uvm_phase phase ); 
    super.build_phase (phase) ; 
    cov_export = new ("cov_export" ,this) ; 
    cov_fifo = new ("cov_fifo" ,this) ; 
endfunction

function void connect_phase (uvm_phase phase ) ; 
    super.connect_phase (phase) ; 
    cov_export.connect (cov_fifo.analysis_export) ; 
endfunction

covergroup cg ; 
    cp1 : coverpoint seq_item.rx_data [9:8] {
        bins write_add = {2'b00} ; 
        bins wite_data = {2'b01} ; 
        bins read_add = {2'b10} ; 
        bins read_data = {2'b11} ; 
        bins write_trans = ( 2'b00 => 2'b01  ) ;
        bins read_trans = ( 2'b10 => 2'b11  ) ;
        bins write_read_trans = ( 2'b01 => 2'b10  ) ;
        bins trans = ( 2'b00 => 2'b01  => 2'b10 => 2'b11 ) ; 
    }

    cp2 : coverpoint seq_item.SS_n {
        bins normal_duration = (1 => 0 [*13] => 1 ) ; 
        bins extended_duration = (1 => 0 [*23] => 1 ) ; 
    }

    cp3 : coverpoint seq_item.MOSI {
        bins write_add = (0 => 0 => 0) ; 
        bins wite_data = (0 => 0 => 1) ; 
        bins read_add = (1 => 1 => 0) ; 
        bins read_data =(1 => 1 => 1) ;

    } 

    cp4 : cross cp2 , cp3  {
        bins write_add = binsof (cp2.normal_duration) && binsof (cp3.write_add) ; 
        bins wite_data = binsof (cp2.normal_duration) && binsof (cp3.wite_data) ; 
        bins read_add = binsof (cp2.normal_duration) && binsof (cp3.read_add) ; 
        bins read_data = binsof (cp2.extended_duration) && binsof (cp3.read_data) ; 
        option.cross_auto_bin_max = 0 ; 
    } 
    
endgroup

function new (string name = "SPI_cov" , uvm_component parent = null ) ; 
    super.new (name , parent ) ;
    cg = new () ;
endfunction

task run_phase (uvm_phase phase);
    super.run_phase (phase) ; 
    seq_item = SPI_seq_item :: type_id :: create ("seq_item") ; 
    forever begin
        cov_fifo.get (seq_item) ; 
        cg.sample () ;
    end
endtask

endclass
endpackage