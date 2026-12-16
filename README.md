True Dual Port RAM

About

This project is about designing a 32-bit × 256-location Dual-Port RAM using Verilog.

Port A is used to write data, and Port B is used to read data.

Specifications

Data Width: 32 bits

Memory Depth: 256

Address Width: 8 bits

Tool: Xilinx Vivado 2025.1

Files

true_dual_port_ram.v – RAM design.

ram_dp.v – Main RAM module.

ram_dp_generic.v – RAM implementation.

tb_ram_32.v – Testbench.

3.1 RAM Simulation

The RAM is tested by writing and reading data using two ports.

3.2 Automatic Memory Test

Write data into all 256 locations.

Read the data from all locations.

Compare the read data with the expected data.

Count any errors.

Output

Addresses tested : 256
Errors           : 0
RESULT           : PASS

Conclusion

The RAM was successfully simulated. All 256 locations were tested, and no errors were found.

Repository

https://github.com/s-bear/verilog-basics
