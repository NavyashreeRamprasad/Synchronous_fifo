vlib work
vlog fifo_tb.v
vsim -novopt -suppress 12110  tb -l syn_fifo.log +testcase=CONCURRENT
add wave sim:/tb/*
run -all
