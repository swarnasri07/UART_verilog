module uart_top(
    input clk,
    input rst,
    input rx,
    output tx,
    output [7:0] led
);

wire tick;
wire baud_tick;
wire busy;

wire [7:0] rx_data;
wire rx_done;

reg [7:0] tx_data;
reg tx_start;

// Baud Generator
baud_gen bg(
    .clk(clk),
    .rst(rst),
    .tick(tick),
    .baud_tick(baud_tick)
);

// UART Receiver
receiver r(
    .clk(clk),
    .rst(rst),
    .tick(tick),
    .data_sr(rx),
    .rx_data(rx_data),
    .rx_done(rx_done)
);

// UART Transmitter
transmitter t(
    .clk(clk),
    .rst(rst),
    .tx_data(tx_data),
    .baud_tick(baud_tick),
    .tx_start(tx_start),
    .data_sr(tx),
    .busy(busy)
);


assign led = rx_data;

// Echo Logic
always @(posedge clk or posedge rst) begin
    if(rst) begin
        tx_data  <= 8'd0;
        tx_start <= 1'b0;
    end
    else begin
        tx_start <= 1'b0;          
        if(rx_done &&!busy) begin
            tx_data  <= rx_data;   
            tx_start <= 1'b1;      // pulse for exactly one clock
        end
    end
end
endmodule