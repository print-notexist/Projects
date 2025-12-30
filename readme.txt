This is an 8-bit ALU(Arithmetic Logic Unit). It is built to have sequential behaviour with outputs as it takes and gives signals through registers. It is meant to handle unsigned ONLY.

It has a total of 12 operators and has opcodes attached to it from which they can be chosen. The overall pin architecture is four inputs - 2 8-bit operands, 1 4-bit opcode and one carry_in flag 
used conditionally. A clock is also needed to time the reads and writes and to facilitate division which alone does happen sequentially. The outputs are 1 16-bit output and a carry_out. All the operations are combinational except division which was done in sequential.

1)Adder(Carry Lookahead Architecture):

A carry look ahead adder is used to do the addition. The basic idea is to unroll the modularity loop to reduce some of the harshest waiting delays in ALU calculations, namely, the carry chain. 
However fan-out and fan-in becomes an issue when using a lot of gates at the same level and hence the 8 bit addition problem, was broken down into 2 4-bit addition problems with a linking carry. 
This is significantly faster the regular ripple carry adder where each bit waits for its previous carry.

2)Subtraction:

Subtraction can be performed using the adder itself by inverting the second operand using two's complement. however, the sign would have to be interpreted seperately as this ALU is explicitly 
unsigned. So a sign bit has been exclusively given for subtraction alone as it is the only operation that is capable of producing negatives even when the inputs are positive. The sign bit works by 
examining the carry bit. When the carry is 1, it means the result was positive. Else, the result would have to inverted via two's complement again to get the actual magnitude of the subtraction. 
The sign bit itself will let you know that you are looking at the magnitude.

3)negate

This does the two's complement for subtraction and can also be independently called using the opcodes too. Two's complement is derived by inverting the binary form and adding 1. However, sending 
it back to the CLA adder to just add 1 would be a genuine waste of CPU resources. Hence, the logic was changed to invert the bits that comes after the first 1 when counting from the LSB, which is 
another convenient logic for two's complement.

-)FA,HA

simple full and half adders were designed for single bits. Even though ripple carry adder was not used, these single bit adders would come in handy for multiplication where we would ditch the 
conventional method once again.

4)Multiply (DADDA)

multiplication is a mind blowingly parallel process. We have already realized this and that is why use array multiplicaiton for conventional designs. But the number of adders, both full and half, 
are incredibly high. Is all this hardware cost necessary? Probably not. Multiplication can be thought more of a column problem than a row problem. Instead of trying to think in rows and carries, 
they can be thought as column reductions and in this approach, adders can be thought of as compressors, compressing the columns. so a half adder would take 2 inputs and 2 outputs, hence its a 2:2 
compressor and a full adder would take 3 inputs and give 2 outputs, its 3:2 compressor. But using these aggressively on every column is not a good idea either, however tempting it might sound. The 
reason for this is the fact that after a point the compression will just start moving the elements to the right of the operating array which will speed up the earlier cycles and delay the later 
cycles. hence, DADDA provides a limit of how much compression each column can take before it simply shifts elements instead of getting rid of them.

This particular tree was hand designed using a simple wire array,2:2 and 3:2 compressors. none of the wires were left floating to avoid high impedance(z) or indeterminant(x) states. However an adder would have to be used at the end in order to finish the last 16 bit addition. Hence two 8-bit CLA adders were chained for this. This is why multiplication is so latency-expensive in hardware.

5)left shift, right shift

Just a defined shift register and can take a 1-bit input on the value to be added to the shifting bit.

6)incrementer, decrementer

These modules again are designed in order to function independently wihtout wasting propogation time at the ALU. It takes advantage of the fact that one of the operands are defined to create an extremely fast chain.

7)greater_than,lesser_than,equal

All these modules work using subtraction and analyse the convenient sign bit to find out the logic. After obsessing over not using the adder for any of the previous modules, a compromise was made here because the alternate is even costlier, as logic would have to be defined to check each bit against one another and the fan-out and fan-in becomes massive. By that point, using the adder makes a lot more sense.

8)division(restoring division)

division uses restoring division algorithm for its sheer simplicity. It also saves a lot of hardware area and since all the other modules tried to aggressively reduce timing by compromising area and power, division was intentionally chosen to do the reverse. This is because division is performed significantly lesser number of times in real world applicaions and hence the extended waiting time is justified. It is also sequential so it is the only operation that can store in registers making it the ideal choice to save hardware. 


SCOPE FOR IMPROVEMENTS
1)signed

the current design only works for unsigned, hence handling signed is a top priority

2)better division algorithms
restoring division algorithm was chosen here as a compromise so any improvement to division would be helpful

3)multiplication hand coding
the DADDA tree was metriculously hand coded for its result, any means to automate the tree generation would reduce effort and increase readability

4)readability
The modules use very recurring names, hoping it would help correlating when modularizing.However, this just ends up being more confusing.

5)reset logic

The current code will only work on simulation as there is no reset logic for the whole circuit, once added, it will be silicon ready.
