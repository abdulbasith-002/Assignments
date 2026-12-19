This project is a basic Asynchronous FIFO (First In, First Out) designed using Verilog HDL.

It stores 64 words, with each word having 8 bits. It uses two independent clocks for writing and reading data.

Project Specifications

FIFO Depth: 64

Data Width: 8 bits

Write Clock: clkA

Read Clock: clkB

Reset: Active HIGH

Data Pattern: 00, 01, 02, 03 (repeating)

FSM Design

The project contains two FSM controllers:

Write FSM: Checks FULL and writes data when space is available.

Read FSM: Checks EMPTY and reads data when data is available.

How to Run

Create a project in Vivado.

Add all design Verilog files.

Add tb_async_fifo.v under Simulation Sources.

Set tb_async_fifo as the simulation top.

Run Behavioral Simulation.

Enter run 60 us in the Tcl Console.