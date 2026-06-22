module syn_fifo(clk,rst,full,empty,underflow,overflow,wr_en,rd_en,wdata,rdata);
//PARAMETERS
parameter DEPTH= 16;
parameter WIDTH = 32;
parameter PTR_WIDTH = $clog2(DEPTH);

//PORT SIGNALS
input clk,rst; //GLOBAL SIGNALS
input wr_en,rd_en; //READ AND WRITE ENABLE
input [WIDTH-1:0] wdata;
output reg [WIDTH-1:0] rdata;
output reg full,empty,underflow,overflow;//OUTPUT SIGNALS

//INTERNAL SIGNALS 
reg [PTR_WIDTH-1:0] wr_ptr,rd_ptr;
reg wr_toggle, rd_toggle;
integer i;

//register to store data
reg [WIDTH-1:0] fifo [DEPTH-1:0];

always@(posedge clk) begin

if(rst==1) begin //	RESET OPERATION
rdata=0;
full=0;
empty=1;
underflow=0;
overflow =0;
wr_ptr=0;
rd_ptr=0;
wr_toggle =0;
rd_toggle=0;
for(i=0;i<DEPTH;i=i+1) begin
	fifo[i]=0;
	end
end

else begin
overflow=0;
underflow=0;
	if(wr_en==1) begin //WRITE OPERATION
		if(full==1)
			overflow=1;
		else begin
			fifo[wr_ptr]=wdata;
			if(wr_ptr==DEPTH-1) begin
				wr_toggle = ~wr_toggle;
				wr_ptr=0;
			end
			else
				wr_ptr = wr_ptr+1;
		end
	end 


	if(rd_en==1) begin //READ OPERATION
		if(empty==1)
			underflow=1;
		else begin
			rdata=fifo[rd_ptr];
			if(rd_ptr==DEPTH-1) begin
				rd_toggle = ~rd_toggle;
				rd_ptr=0;
			end
			else
				rd_ptr = rd_ptr+1;
		end
	end 

end
end
always@(*) begin //FULL AND EMPTY CONDITIONS
empty =0;
full=0;
if(wr_ptr==rd_ptr && wr_toggle==rd_toggle)
	empty=1;
else if(wr_ptr==rd_ptr && wr_toggle!=rd_toggle)
	full=1;
end

endmodule
