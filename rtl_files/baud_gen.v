module baud_gen #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 9600,
    parameter OVERSAMPLE = 16
)(
    input clk,
    input rst,
    output reg tick,
	output reg baud_tick
);
localparam integer SAMPLE = CLK_FREQ / (BAUD_RATE * OVERSAMPLE);
reg [$clog2(SAMPLE)-1:0] count;

always@(posedge clk or posedge rst) begin
	if(rst) begin
		count<=0;
		tick<=1'b0;
	end

	else begin
		tick <= 1'b0;
		if(count==SAMPLE-1) begin
			 tick<=1'b1;
			 count<=0;
		end
		else begin
			count<=count+1;
		end
	end  	
end

reg [3:0] cnt;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        cnt <= 4'd0;
        baud_tick <= 1'b0;
    end
    else begin
        baud_tick <= 1'b0;

        if(tick) begin
            if(cnt == 4'd15) begin
                cnt <= 4'd0;
                baud_tick <= 1'b1;
            end
            else begin
                cnt <= cnt + 1'b1;
            end
        end
    end
end

endmodule
