module SPI_sva (MOSI , clk, rst_n, SS_n, tx_valid , tx_data,
                 rx_data ,rx_valid, MISO) ; 

input logic  MOSI , clk, rst_n, SS_n, tx_valid ,rx_valid, MISO  ;
input logic [7:0] tx_data;
input logic [9:0] rx_data;


sync_rst : assert property ( @ (posedge clk)  (rst_n == 0 ) |=> ((MISO == 0) && (rx_valid == 0) && (rx_data == 0) ) ) ;

rx_valid_check1 : assert property ( @ (posedge clk) disable iff (!rst_n) ( 
      ((SS_n & rst_n) ##1 (!SS_n & rst_n) ##1 (!MOSI & rst_n) ##1 (!MOSI & rst_n) ##1 (!MOSI & rst_n)  ) ) |-> ##10 (rx_valid && SS_n )) ; 


rx_valid_check2 : assert property ( @ (posedge clk) disable iff (!rst_n) ( 
     ((SS_n & rst_n) ##1 (!SS_n & rst_n) ##1 (!MOSI & rst_n) ##1 (!MOSI & rst_n) ##1 (MOSI & rst_n)  ) ) |-> ##10 (rx_valid && SS_n )) ; 

rx_valid_check3 : assert property ( @ (posedge clk) disable iff (!rst_n) ( 
     ((SS_n & rst_n) ##1 (!SS_n & rst_n) ##1 (MOSI & rst_n) ##1 (MOSI & rst_n) ##1 (!MOSI & rst_n)  ) ) |-> ##10 (rx_valid && SS_n )) ; 
      
rx_valid_check4 : assert property ( @ (posedge clk)  disable iff (!rst_n) ( 
 ((SS_n & rst_n) ##1 (!SS_n & rst_n) ##1 (MOSI & rst_n) ##1 (MOSI & rst_n) ##1 (MOSI & rst_n)  )   ) |-> ##10 (rx_valid == 1 )) ; 
 
endmodule