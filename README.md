# Full-Duplex UART Controller (Verilog)

A full-duplex **8N1 UART transceiver** built from scratch in Verilog, combining a parameterized baud-rate generator, 16× oversampling, FSM-driven TX/RX engines, input synchronization and start-bit/edge detection, dual FPGA top-level wrappers, and real-time hardware verification with **PuTTY**.

## Highlights

- **8N1 Serial Framing**: 8 data bits (LSB-first), no parity, and 1 stop bit over an idle-high line with active-low start bits.
- **Parameterized Baud Generator**: Configurable `CLK_FREQ` (default `100 MHz`), `BAUD_RATE` (default `9600 bps`), and `OVERSAMPLE` (default `16`), generating an oversampling `tick` pulse and a divided `baud_tick` pulse.
- **FSM-Based Transceiver**: Dedicated 4-state TX and RX controllers (`IDLE`, `START`, `DATA`, `STOP`) with mid-bit sampling and `busy` / `rx_done` handshaking.
- **Asynchronous Line Handling**: Structured around input synchronization and edge/start-bit detection to capture incoming frames reliably.
- **Dual Top-Level Modes**:
  - **Echo mode** (`top/top.v`): Mirrors received bytes back out on `tx` while driving `led[7:0]` with `rx_data`.
  - **Switch/button TX mode** (`top/not_echo.v`): Transmits `sw[7:0]` on `btn` when `!busy` while displaying `rx_data` on `led[7:0]`.
- **FPGA & PuTTY Verified**: Synthesized, programmed onto FPGA hardware, and tested live against a host PC via PuTTY.

## Working

| File | Role in the Design |
| :--- | :--- |
| `rtl/baud_gen.v` | Clock divider producing the 16× oversampling `tick` and 1× `baud_tick` timing strobes |
| `rtl/tx.v` | Serializer FSM that latches `tx_data`, frames start/stop bits, shifts LSB-first on `baud_tick`, and exposes `busy` |
| `rtl/rv.v` | Deserializer FSM that catches start-bit transitions, samples data bits with oversampling, and asserts `rx_done` with `rx_data` |
| `top/top.v` | Echo top-level (`uart_top`) wiring RX directly to TX for loopback checks plus LED readout |
| `top/not_echo.v` | Manual-transmit top-level (`uart_top`) pairing switch/button TX triggers with LED RX monitoring |

## Architecture

```text
                        ┌───────────────────────────────┐
                        │      baud_gen.v (16x)         │
                        │   tick ────────┬── baud_tick  │
                        └────────────────┼───────────────┘
                                         │
           ┌─────────────────────────────┼───────────────────────────┐
           ▼                             ▼                           ▼
┌─────────────────────┐        ┌─────────────────────┐       ┌─────────────────────┐
│      rv.v (RX)      │        │  top.v (Echo Ctrl)  │       │      tx.v (TX)      │
│ rx ──▶ rx_data      │───────▶│ rx_done & !busy     │──────▶│ tx_data ──▶ tx      │
│        rx_done      │        │ led[7:0] = rx_data  │       │ busy                │
└─────────────────────┘        └─────────────────────┘       └─────────────────────┘
