interface SPI_if (input clk ) ;

logic   MOSI , rst_n , SS_n, tx_valid ;
logic [7:0] tx_data;
logic [9:0] rx_data;
logic rx_valid, MISO; 
logic rx_valid_ref , MISO_ref ; 
logic [9:0] rx_data_ref ;

endinterface