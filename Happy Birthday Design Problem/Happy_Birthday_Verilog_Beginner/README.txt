Happy Birthday Design Problem - Beginner Verilog

DOB: 9 April 2006
Birthday pattern: 010001001
Month encoding: April = 0100 (4 bits)
Date encoding: 9 = 01001 (5 bits)

Files:
1. birthday_transmitter.v - Sends 10-bit counter data serially, LSB first.
2. birthday_detector.v - Detects the 9-bit birthday pattern and counts matches.
3. seven_segment.v - Converts a BCD digit into a common-cathode 7-segment code.
4. happy_birthday_top.v - Connects the transmitter, detector, one-second counter,
   and four seven-segment decoders.

Clock:
10 kHz
10,000 clock cycles = 1 second

Top module:
happy_birthday_top

Note:
The seven-segment decoder assumes common-cathode hardware and segment order
a,b,c,d,e,f,g. The RTL is beginner-oriented; simulate and verify it in your
chosen Verilog simulator before hardware use.
