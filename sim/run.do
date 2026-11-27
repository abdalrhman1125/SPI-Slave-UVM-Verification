vlib work
vlog -f src_files.list +cover +define+SIM
vsim -voptargs=+acc work.top -classdebug -uvmcontrol=all -cover
run 0 
add wave /top/SPIif/*
coverage save spi_slave.ucdb -onexit -du work.SLAVE
run -all