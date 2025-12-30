module CLA_4bit(S,Ca,A,B,C);
	input [3:0]A,B;
	input C;
	output [3:0]S;
	output Ca;
	wire [2:0]w;
	assign w[0] = A[0]&B[0] | (A[0]^B[0])&C;
	assign w[1] = A[1]&B[1] | (A[1]^B[1])&A[0]&B[0] | (A[1]^B[1])&(A[0]^B[0])&C;
	assign w[2] = A[2]&B[2] | (A[2]^B[2])&A[1]&B[1] | (A[2]^B[2])&(A[1]^B[1])&A[0]&B[0] | (A[2]^B[2])&(A[1]^B[1])&(A[0]^B[0])&C;
	assign Ca   = A[3]&B[3] | (A[3]^B[3])&A[2]&B[2] | (A[3]^B[3])&(A[2]^B[2])&A[1]&B[1] | (A[3]^B[3])&(A[2]^B[2])&(A[1]^B[1])&A[0]&B[0] | (A[3]^B[3])&(A[2]^B[2])&(A[1]^B[1])&(A[0]^B[0])&C;
	assign S[0] = A[0]^B[0]^C;
	assign S[1] = A[1]^B[1]^w[0];
	assign S[2] = A[2]^B[2]^w[1];
	assign S[3] = A[3]^B[3]^w[2];
endmodule

module adder(S,Ca,A,B,C);
	input [7:0]A,B;
	input C;
	output [7:0]S;
	output Ca;
	wire w;
	CLA_4bit CLA1(S[3:0],w,A[3:0],B[3:0],C);
	CLA_4bit CLA2(S[7:4],Ca,A[7:4],B[7:4],w);
	
endmodule

module subtract(S,Ca,Sign,A,B,C);
	input [7:0]A,B;
        input C;
        output reg [7:0]S;
        output Ca;
	wire Carry;
	output reg Sign;
	wire [7:0]w,temp,neg;
	assign w = ~B;
	adder add (
    		.S   (temp),
    		.Ca  (Carry),
    		.A   (A),
    		.B   (w),
    		.C (C)
		);

	assign Ca = Carry;
	negate_fr negate(neg,temp);
	always @(*) begin
		if(Carry) begin
			S = temp;
			Sign = 1'b0;
	        end 
		else begin
			S = neg;	
			Sign = 1'b1;
		end
end
endmodule

module negate_fr(B,A);
	input [7:0]A;
	output [7:0]B;
	wire [7:0]seen;
	assign seen[0] = A[0];
	genvar i;
	generate
		for(i=1; i<8;i=i+1)
			assign seen[i] = seen[i-1] | A[i];
	endgenerate
	assign B[0] = A[0];
	generate
		for(i=1;i<8;i=i+1)
			assign B[i] = seen[i-1]^A[i];
	endgenerate
	
endmodule

module FA(S,Ca,A,B,C);
	input A,B,C;
	output S,Ca;
	assign S = A ^ B ^ C;
	assign Ca = ((A^B)&C) | (A&B);
endmodule

module HA(S,Ca,A,B);
	input A,B;
	output S,Ca;
	assign S = A^B;
	assign Ca = A&B;
endmodule

module multiply(C,A,B);
	input [7:0]A,B;
	output [15:0]C;
	wire [15:0]pp[7:0];
	wire [41:0]S,Ca;
	wire [1:0]carry;
	wire [15:0]temp;
	genvar i;
	genvar k;
	generate
		for(i = 0; i<8; i=i+1)
		begin
			for(k=0;k<16;k=k+1)
			begin
				if((i<=k)&&(k<(i+8))) begin
				
					assign pp[i][k] = A[i]&B[k-i];
				end
				
				else
				begin
					assign pp[i][k] = 1'b0;
				end
			end
		end 
		
	endgenerate
	HA ha1(S[0],Ca[0], pp[0][6],pp[1][6]);
	FA fa1(S[1],Ca[1], pp[0][7],pp[1][7],pp[2][7]);
	HA ha2(S[2],Ca[2], pp[3][7],pp[4][7]);
	FA fa2(S[3],Ca[3], pp[1][8],pp[2][8],pp[3][8]);
	HA ha3(S[4],Ca[4], pp[4][8],pp[5][8]);
	FA fa3(S[5],Ca[5], pp[2][9],pp[3][9],pp[4][9]);

	HA ha4(S[6],Ca[6], pp[0][4],pp[1][4]);
	FA fa4(S[7],Ca[7], pp[0][5],pp[1][5],pp[2][5]);
	HA ha5(S[8],Ca[8], pp[3][5],pp[4][5]);
	FA fa5(S[9],Ca[9], pp[2][6],pp[3][6],S[0]);
	FA fa6(S[10],Ca[10], pp[4][6],pp[5][6],pp[6][6]);
	FA fa7(S[11],Ca[11], S[1],S[2],Ca[0]);
	FA fa8(S[12],Ca[12], pp[5][7],pp[6][7],pp[7][7]);
	FA fa9(S[13],Ca[13], S[3],S[4],pp[6][8]);
	FA fa10(S[14],Ca[14], pp[7][8],Ca[1],Ca[2]);
	FA fa11(S[15],Ca[15], pp[7][9],pp[6][9],pp[5][9]);
	FA fa12(S[16],Ca[16], S[5],Ca[3],Ca[4]);
	FA fa13(S[17],Ca[17], pp[5][10],pp[4][10],pp[3][10]);
	FA fa14(S[18],Ca[18], pp[6][10],pp[7][10],Ca[5]);
	FA fa15(S[19],Ca[19], pp[6][11],pp[5][11],pp[4][11]);
	
	HA ha7(S[20],Ca[20], pp[0][3],pp[1][3]);
	FA fa16(S[21],Ca[21], pp[2][4],pp[3][4],pp[4][4]);
	FA fa17(S[22],Ca[22], pp[5][5], S[8],Ca[6]);
	FA fa18(S[23],Ca[23], S[9],S[10],Ca[7]);
	FA fa19(S[24],Ca[24], S[11],S[12],Ca[9]);
	FA fa20(S[25],Ca[25], S[13],S[14],Ca[11]);
	FA fa21(S[26],Ca[26], S[15],S[16],Ca[13]);
	FA fa22(S[27],Ca[27], S[17],S[18],Ca[15]);
	FA fa23(S[28],Ca[28], S[19],pp[7][11],Ca[17]);
	FA fa24(S[29],Ca[29], pp[7][12],pp[6][12],pp[5][12]);
	
	HA ha6 (S[30],Ca[30], pp[0][2],pp[1][2]);
	FA fa26(S[31],Ca[31], pp[2][3],S[20],pp[3][3]);
	FA fa27(S[32],Ca[32], S[6],S[21],Ca[20]);
	FA fa28(S[33],Ca[33], S[7],S[22],Ca[21]);
	FA fa29(S[34],Ca[34], S[23],Ca[8],Ca[22]);
	FA fa30(S[35],Ca[35], S[24],Ca[10],Ca[23]);
	FA fa31(S[36],Ca[36], S[25],Ca[12],Ca[24]);
	FA fa32(S[37],Ca[37], S[26],Ca[14],Ca[25]);
	FA fa33(S[38],Ca[38], S[27],Ca[16],Ca[26]);
	FA fa34(S[39],Ca[39], S[28],Ca[18],Ca[27]);
	FA fa35(S[40],Ca[40], S[29],Ca[19],Ca[28]);
	FA fa36(S[41],Ca[41], Ca[29],pp[6][13],pp[7][13]);
	
	adder add1(temp[7:0],carry[0],{S[35:30],pp[0][1],pp[0][0]},{Ca[34:30],pp[2][2],pp[1][1],1'b0},1'b0);
	adder add2(temp[15:8],carry[1],{1'b0,pp[7][14],S[41:36]},{1'b0,Ca[41:35]},carry[0]);
	assign C = temp;
endmodule

module shift_left(B,A,fill,carry);
	input [7:0]A;
	input fill;
	output [7:0]B;
	output carry;
	assign B = {A[6:0],fill};
	assign carry = A[7];
endmodule

module shift_right(B,A,fill,carry);
         input [7:0]A;
         input fill;
         output [7:0]B;
	output carry;
         assign B = {fill,A[7:1]};
         assign carry = A[0];
endmodule

module incrementer(B,A);
	input [7:0]A;
	output [7:0]B;
	wire [7:0]w;
	assign w[0] = A[0];
	assign B[0] = ~A[0];
	genvar i;
	generate
		for(i=1;i<8;i=i+1)
		begin
			assign B[i] = A[i]^w[i-1];
			assign w[i] = A[i]&w[i-1];
		end
	endgenerate
endmodule

module decrementer(B,A);
	input [7:0]A;
	output[7:0]B;
	wire  [7:0]w;
	assign w[0] = A[0];
	assign B[0] = ~A[0];
	genvar i;
	generate
		for(i=1;i<8;i=i+1)
		begin
			assign B[i] = ~(A[i]^w[i-1]);
			assign w[i] = A[i]|w[i-1];
		end
	endgenerate
endmodule

module greater_than(Ca,A,B);
	output Ca;
	input [7:0]A,B;
	wire equal,carry,sign;
	wire [7:0]C;
	subtract sub(C,carry,sign,A,B,1'b1);
	assign equal = ~|C;
	assign Ca = ~equal & carry;
endmodule
	
module lesser_than(C,A,B);
	input [7:0]A,B;
	output C;
	wire w;
	greater_than mod(w,B,A);
	assign C = ~w;
endmodule

module equal(Ca,A,B);
	input [7:0]A,B;
	output Ca;
	wire [7:0]w;
	wire unused, unused1;
	subtract sub(.S(w),.A(A),.B(B),.C(1'b1),.Ca(unused),.Sign(unused1));
	assign Ca = ~|w;
endmodule

module sixteen_greater_equal(C,A,B);
	input [15:0]A,B;
	output C;
	wire mid_carry,eq,first_carry;
	greater_than gr(mid_carry,A[15:8],B[15:8]);
	equal equal1(eq,A[15:8],B[15:8]);
	greater_than gr1(first_carry,A[7:0],B[7:0]);
	assign C = (mid_carry) | (eq&first_carry);
endmodule


module division(C,A,B,clk,en);
	input [7:0]A,B;
	input en;
	output reg [15:0]C;
	reg [4:0]counter;
	reg [7:0]Q,Q_n;
	reg [15:0]D,E,D_n,E_n,D_mid;
	reg one_cycle;
	input clk;
	typedef enum logic[1:0] {
		load, run, ready} state_t;
	state_t process;
	wire greater,teleport;
	wire [7:0]Q_mid,Q_more_mid;
	wire [15:0]E_mid;
	always @(posedge clk)
	begin
		case (process)
		
		load:begin
			if(en)
			begin
				D[7:0] <= A;
				E[15:8] <= B;
				process <= run;
				counter <= 4'b1000;
				one_cycle <= 1'b0;
				C <= 16'b0000000000000000;
				D_n <= 0;
				E_n <= 0;
				D[15:8] <= 0;
				E[7:0] <= 0;
			end
		end
		run:begin
			if(counter == 0)
				begin
				process <=ready;
				C[15:8] <= Q;
				C[7:0] <= D[7:0];
				end
			else
			begin
				counter <= counter -1;
				Q <= Q_n;
				D <= D_n;
				E <= E_n;
			end
		end
		ready:begin
			if(~one_cycle)
				one_cycle <= 1'b1;
			else
			begin
				process <= load;
				one_cycle <= 1'b0;
				
			end
		end

		default:process <= load;

		endcase


	end
	shift_right sr1(E_mid[15:8],E[15:8],1'b0,teleport);
	shift_right sr2(.B(E_mid[7:0]),.A(E[7:0]),.fill(teleport));
	sixteen_greater_equal eq(.C(greater),.A(E_mid),.B(D));
	subtract sub(.S(D_mid[7:0]),.A(D[7:0]),.B(E_mid[7:0]),.C(1'b1));
	shift_left sl1(.B(Q_mid),.A(Q),.fill(1'b1));
	shift_left sl2(.B(Q_more_mid),.A(Q),.fill(1'b0));
	
	always @(*)
	begin
		D_mid[15:8] = 0;
		if(~greater)
		begin
			Q_n = Q_mid;
			E_n = E_mid;
			D_n = D_mid;
		end
		else
		begin
			Q_n = Q_more_mid;
			D_n = D;
			E_n = E_mid;
		end
end
endmodule		
typedef enum logic[3:0]{
                         add2,
                         sub2,
                         neg2,
                         mult2,
                         lsr2,
                         lsl2,
                         inc2,
                         dec2,
                         greater2,
                         lesser2,
                         equal2,
                         div2} state;

module arithmetic_logic_unit(input state opcode,input [7:0]A, input [7:0]B, output reg [15:0]C, input carry_in, output reg carry_out, input clk);
	
	reg unused,ca_add,ca_sub,ca_lsr,ca_lsl,greater,lesser,equal;
	reg [7:0]adder_out,sub_out,neg,lsr,lsl,inc,dec;
	reg [15:0] mult,div;
	adder        add1(adder_out,ca_add,A,B,carry_in);
	subtract     sub1(sub_out,unused,ca_sub,A,B,carry_in);
	negate_fr    negate1(neg,A);
	multiply     mult1(mult,A,B);
	shift_left   lsr1(lsr,A,carry_in,ca_lsr);
	shift_right  lsl1(lsl,A,carry_in,ca_lsl);
	incrementer  inc1(inc,A);
	decrementer  dec1(dec,A);
	greater_than greater1(greater,A,B);
	lesser_than  lesser1(lesser,A,B);
	equal        equal1(equal,A,B);
	division     div1(div,A,B,clk,carry_in);
	always @(posedge clk)
	begin	
		C <= 0;
		carry_out <= 0;
		case(opcode)
		add2:begin
			C[7:0] <= adder_out;
			carry_out <= ca_add;
		end
		sub2:begin
			C[7:0] <= sub_out;
			carry_out <= ca_sub;
		end
		neg2:begin
			C[7:0] <= neg;
		end
		mult2:begin
			C <= mult;
		end
		lsr2:begin
			C[7:0] <=lsr;
			carry_out <= ca_lsr;
		end
		lsl2:begin
			C[7:0] <= lsl;
			carry_out <= ca_lsl;
		end
		inc2:begin
			C[7:0] <= inc;
		end
		dec2:begin
			C[7:0] <= dec;
		end
		greater2:begin
			carry_out <= greater;
		end
		lesser2:begin
			carry_out <= lesser;
		end
		equal2:begin
			carry_out <= equal;
		end
		div2:begin
			C <= div;
		end
		endcase
	end
endmodule
