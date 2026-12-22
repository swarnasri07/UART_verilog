module transmitter (input clk, input rst, input [7:0]tx_data, input baud_tick, input tx_start,
					output reg data_sr, output busy);
reg[1:0]current_state,next_state;
reg [7:0]tx_reg;
reg [2:0]count;
parameter [1:0]idle =2'b00, start =2'b01,data=2'b10, stop=2'b11;
always@(posedge clk or posedge rst) begin
	if(rst) current_state<=idle;
	else current_state<=next_state;
end

assign busy=!(current_state==idle);

always@(posedge clk or posedge rst)begin
    if(rst) count<=0;
    else begin 
        if(current_state==data) begin
            if(baud_tick) count<=count+1;
        end
        else count<=0;

        if(current_state==idle && tx_start) tx_reg<=tx_data;
    end
end

always @(*) begin
	next_state=current_state;
	if(tx_start &&current_state==idle) next_state=start;
	else if(baud_tick && current_state==start) next_state=data;
	else if(count==3'b111 &&current_state==data&& baud_tick) next_state=stop;
	else if(current_state==stop &&baud_tick) next_state=idle;
	
end

always@(posedge clk or posedge rst)begin
	if(rst) data_sr<=1'b1;
	else begin
		if(current_state==start) data_sr<=1'b0;
		else if(current_state ==idle) data_sr<=1'b1;
		else if (current_state ==data) 
		data_sr<=tx_reg[count];
		else if(current_state==stop) data_sr<=1'b1;
	end
end

endmodule 
