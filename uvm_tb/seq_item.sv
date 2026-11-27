package SPI_seq_item_pkg ; 
import uvm_pkg :: * ; 
`include "uvm_macros.svh"

class SPI_seq_item extends uvm_sequence_item ; 
    `uvm_object_utils (SPI_seq_item) ; 

    typedef enum  { WRITE_ADD = 3'b000 , WRITE_DATA = 3'b001 , READ_ADD = 3'b110 , READ_DATA = 3'b111  } state ;
    rand logic  rst_n, SS_n, tx_valid ;
    logic MOSI ; 
    rand logic [10:0] MOSI_BUS ;
    rand logic [7:0] tx_data;
    logic [9:0] rx_data;
    logic [9:0] rx_data_ref ;
    logic rx_valid,rx_valid_ref , MISO_ref,  MISO;
    static int counter = 0  ; 
    static int index = 0 ;  

    function new (string name = "SPI_seq_item" );
        super.new (name) ; 
    endfunction

    constraint rst_const 
       { rst_n dist {1 := 98 , 0 := 2 } ; } 
    
    constraint SS_n_const 
        {
            if (counter == 0 )
                SS_n == 1 ; 
            else 
                SS_n == 0 ; 
         } 

    constraint valid_states 
        { MOSI_BUS [10 : 8 ] inside {3'b000 ,3'b001 , 3'b110 , 3'b111 } ; } 

    constraint tx_valid_cont 
        { if ((MOSI_BUS [10:8] ==  READ_DATA) &&  (counter < 11 ))  
                tx_valid == 1 ;
          else
                tx_valid == 0 ; 
             }

    function void pre_randomize (); 
        if (counter> 0 )  begin 
            counter -- ;
            if (counter == 0 ) 
                MOSI_BUS.rand_mode (1) ; 

            if (MOSI_BUS [10:8] == READ_DATA) begin
                if ((counter < 22) && (index > 0)) begin
                    MOSI = MOSI_BUS [index - 1] ; 
                    index -- ; 
                end
            end
            else if ((counter < 12) && (index > 0)) begin
                MOSI = MOSI_BUS [index - 1] ; 
                index -- ;
            end 
        end

    endfunction

    function void post_randomize () ;  
        if  ((counter == 0) || (!rst_n))   begin
            index = 11 ; 
            if (MOSI_BUS [10:8] == READ_DATA)  
                counter = 24 ; 
            else 
                counter = 14 ;  
            MOSI_BUS.rand_mode (0) ; 
        end
    endfunction

endclass
endpackage