import uvm_pkg :: * ; 
import SPI_test_pckg :: * ; 
`include "uvm_macros.svh"
module top ()  ; 

logic clk ; 

initial begin
    clk = 0; 
    forever begin
       #1 clk = ~ clk ; 
    end
end

SPI_if SPIif (clk) ; 

bind SLAVE SPI_sva SPI_sva_inst (.clk (clk) ,
    .rst_n(SPIif.rst_n) , 
    .MOSI(SPIif.MOSI) , 
    .MISO(SPIif.MISO) , 
    .SS_n(SPIif.SS_n) , 
    .tx_valid(SPIif.tx_valid) , 
    .tx_data(SPIif.tx_data) , 
    .rx_data (SPIif.rx_data) , 
    .rx_valid (SPIif.rx_valid)   
 )  ; 

SLAVE DUT (.clk (clk) ,
    .rst_n(SPIif.rst_n) , 
    .MOSI(SPIif.MOSI) , 
    .MISO(SPIif.MISO) , 
    .SS_n(SPIif.SS_n) , 
    .tx_valid(SPIif.tx_valid) , 
    .tx_data(SPIif.tx_data) , 
    .rx_data (SPIif.rx_data) , 
    .rx_valid (SPIif.rx_valid) 
 ) ;

 SPII  GOLDEN_MODEL  (.clk (clk) ,
    .rst_n(SPIif.rst_n) , 
    .MOSI(SPIif.MOSI) , 
    .MISO(SPIif.MISO_ref) , 
    .SS_n(SPIif.SS_n) , 
    .tx_valid(SPIif.tx_valid) , 
    .tx_data(SPIif.tx_data) , 
    .rx_data (SPIif.rx_data_ref) , 
    .rx_valid (SPIif.rx_valid_ref)   
 ) ;
 

initial begin 
    uvm_config_db # (virtual SPI_if ) :: set (null , "uvm_test_top" ,"IF" ,  SPIif ) ; 
    run_test ("SPI_test") ; 
end
endmodule 