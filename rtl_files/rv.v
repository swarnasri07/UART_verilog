module receiver(
    input clk,
    input rst,
    input tick,
    input data_sr,
    output reg [7:0] rx_data,
    output reg rx_done
);

reg [1:0] current_state,next_state;
reg [7:0] rx_byte;

localparam idle  = 2'b00,
           start = 2'b01,
           data  = 2'b10,
           stop  = 2'b11;

reg [2:0] data_bits;
reg [3:0] sample_count;

// Sample Counter
always @(posedge clk or posedge rst) begin
    if(rst)
        sample_count <= 4'd0;

    else if(tick) begin

        case(current_state)

            idle:
                sample_count <= 4'd0;

            start:
                if(sample_count == 4'd7)
                    sample_count <= 4'd0;
                else
                    sample_count <= sample_count + 1'b1;

            data:
                if(sample_count == 4'd15)
                    sample_count <= 4'd0;
                else
                    sample_count <= sample_count + 1'b1;

            stop:
                if(sample_count == 4'd15)
                    sample_count <= 4'd0;
                else
                    sample_count <= sample_count + 1'b1;

        endcase
    end
end

// Data Bit Counter
always @(posedge clk or posedge rst) begin
    if(rst)
        data_bits <= 3'd0;

    else if(current_state==idle && next_state==start)
        data_bits <= 3'd0;

    else if(current_state==data &&
            sample_count==4'd15 &&
            tick)
        data_bits <= data_bits + 1'b1;
end

// State Register
always @(posedge clk or posedge rst) begin
    if(rst)
        current_state <= idle;
    else
        current_state <= next_state;
end

// Next State Logic
always @(*) begin

    next_state = current_state;

    case(current_state)

        idle:
        begin
            if(!data_sr)
                next_state = start;
        end

        start:
        begin
            if(sample_count==4'd7 &&tick) begin
                if(!data_sr)
                    next_state = data;
                else
                    next_state = idle;
            end
        end

        data:
        begin
            if(data_bits==3'd7 &&
               sample_count==4'd15&&tick)
                next_state = stop;
        end

        stop:
        begin
            if(sample_count==4'd15&&tick)
                next_state = idle;
        end

    endcase

end

// Receive Byte
always @(posedge clk or posedge rst) begin

    if(rst)
        rx_byte <= 8'd0;

    else if(current_state==data &&
            sample_count==4'd15 &&
            tick)
        rx_byte[data_bits] <= data_sr;

end

//output 
always @(posedge clk or posedge rst) begin

    if(rst) begin
        rx_done <= 1'b0;
        rx_data <= 8'd0;
    end

    else begin

        rx_done <= 1'b0;

        if(current_state==stop &&
           sample_count==4'd15 &&
           data_sr&&tick) begin

            rx_done <= 1'b1;
            rx_data <= rx_byte;

        end

    end

end

endmodule