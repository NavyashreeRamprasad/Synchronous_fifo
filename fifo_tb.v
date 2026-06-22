`include "fifo_design.v"
module tb;
parameter DEPTH= 16;
parameter WIDTH = 32;
parameter PTR_WIDTH = $clog2(DEPTH);

reg clk,rst; //GLOBAL SIGNALS
reg wr_en,rd_en; //READ AND WRITE ENABLE
reg [WIDTH-1:0] wdata;
wire [WIDTH-1:0] rdata;
wire full,empty,underflow,overflow;
integer i,j;
reg [8*10:0] testcase;
integer wr_delay, rd_delay;

syn_fifo #(.DEPTH(DEPTH), .WIDTH(WIDTH),.PTR_WIDTH(PTR_WIDTH)) dut(clk,rst,full,empty,underflow,overflow,wr_en,rd_en,wdata,rdata);

always #5 clk = ~clk;

task reset(); begin
	wr_en=0;
	rd_en=0;
	wdata=0;
	rst=1;
	repeat(2)@(posedge clk);
	rst=0;
end
endtask

task write(input integer num);
begin
for (i=0;i<num;i=i+1) begin
	@(posedge clk);
	wr_en =1;
	wdata = $urandom_range(10,100);
	@(posedge clk);
	wr_en=0;
	wdata=0;
end
end
endtask

task read(input integer num);
begin
for (j=0;j<num;j=j+1) begin
	
	@(posedge clk);
	rd_en = 1;
	@(posedge clk);
	rd_en = 0;
end
end
endtask

/*initial begin
	clk=0;
//RESET TESTCASE
	wr_en=0;
	rd_en=0;
	wdata=0;
	rst=1;
	repeat(2)@(posedge clk);
rst=0;
	
//WRITE TESTCASE AND CHECKING FULL
for (i=0;i<DEPTH;i=i+1) begin
	@(posedge clk);
	wr_en =1;
	wdata = $urandom_range(10,100);
	@(posedge clk);
	wr_en=0;
end

//READ TESTCASE AND CHECKING EMPTY
for (i=0;i<DEPTH;i=i+1) begin
	@(posedge clk);
	rd_en = 1;
	@(posedge clk);
	rd_en = 0;
end

//OVERFLOW TESTCASE
for (i=0;i<=DEPTH;i=i+1) begin
	@(posedge clk);
	wr_en =1;
	wdata = $urandom_range(10,100);
	@(posedge clk);
	wr_en=0;
end

//UNDERFLOW TESTCASE
for (i=0;i<=DEPTH;i=i+1) begin
	@(posedge clk);
	rd_en = 1;
	@(posedge clk);
	rd_en = 0;
end

//CONCURRENT READ AND WRITE
fork 
	for (i=0;i<DEPTH;i=i+1) begin
		wr_en =1;
		wdata = $urandom_range(10,100);
		wr_en=0;
	end
	for (j=0;j<=DEPTH;j=j+1) begin
		rd_en = 1;
	end
join
end*/

initial begin
clk=0;
reset();
if(!$value$plusargs("testcase=%s",testcase))
	$display("Input not provided by user");

	$display("testcase:%0s",testcase);
	
case(testcase) 
"RESET": reset(); //PASSED
"FULL": write(DEPTH); //PASSED
"EMPTY":begin write(DEPTH);
			  read(DEPTH);
		end //PASSED
"OVERFLOW": write(DEPTH+1); //PASSED
"UNDERFLOW":begin
			write(DEPTH);
			read(DEPTH+1);
			end //PASSED
"CONCURRENT": begin
			fork
			begin
			//repeat(16) begin
				write(DEPTH);
			//	wr_delay=$urandom_range(0,10);
			//	#wr_delay;
			end 
			//end
			begin
			//repeat(16) begin
				wait(empty==0);
				read(DEPTH);
			//	rd_delay = $urandom_range(0,10);
			//	#rd_delay;
			//end 
			end
			join
end
default:$display("NO TESTCASE PASSED");
endcase
end


initial begin
#10000 $finish();
end



endmodule
