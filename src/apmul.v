module comp(
    input [3:0] A,
    output sum ,carry
);

wire w1,w2,w3;

assign carry = A[0] | A[1];
assign w1 = A[2] | A[3];
assign w2 = A[2] & A[3];
assign w3 = A[0] ^ A[1];

assign sum = w3 ? w2 : w1;

endmodule


module fa(
    input a,b,cin,
    output s,c
);

assign s = a ^ b ^ cin;
assign c = (a&b) | (b&cin) | (cin&a);

endmodule


module apmul(
    input [7:0] a,
    input [7:0] b,
    output [15:0] Out
);

wire [63:0] p;
wire [35:0] s;
wire [35:0] c;

wire [24:0] es;
wire [24:0] ec;

genvar gi, gj;
generate
    for (gi = 0; gi < 8; gi = gi + 1) begin : PP_ROW
        for (gj = 0; gj < 8; gj = gj + 1) begin : PP_COL
            assign p[gi*8+gj] = a[gi] & b[gj];
        end
    end
endgenerate



fa fa1(p[1],p[8],1'b0,s[0],c[0]);
fa fa2(p[2],p[9],p[16],s[1],c[1]);

comp c1({p[24],p[17],p[10],p[3]},s[2],c[2]);
comp c2({p[25],p[18],p[11],p[4]},s[3],c[3]);
comp c3({p[26],p[19],p[12],p[5]},s[5],c[5]);

fa fa3(p[33],p[40],1'b0,s[4],c[4]);

comp c4({p[27],p[20],p[13],p[6]},s[6],c[6]);
fa fa4(p[34],p[41],p[48],s[7],c[7]);

comp c5({p[28],p[21],p[14],p[7]},s[8],c[8]);
comp c6({p[56],p[49],p[42],p[35]},s[9],c[9]);

fa fa9(c[0],s[1],1'b0,s[18],c[18]);
fa fa10(c[1],s[2],1'b0,s[19],c[19]);
fa fa11(p[32],c[2],s[3],s[20],c[20]);
fa fa12(c[3],s[4],s[5],s[21],c[21]);

comp c11({s[6],s[7],c[5],c[4]},s[22],c[22]);
comp c12({s[8],s[9],c[6],c[7]},s[23],c[23]);

fa fa17(c[18],s[19],1'b0,s[31],c[31]);

fa fr4(c[19],s[20],c[31],s[32],c[32]);
fa fr5(c[20],s[21],c[32],s[33],c[33]);
fa fr6(c[21],s[22],c[33],s[34],c[34]);
fa fr7(c[22],s[23],c[34],s[35],c[35]);



fa fe0(p[15],p[22],p[29],es[0],ec[0]);
fa fe1(p[36],p[43],p[50],es[1],ec[1]);
fa fe2(p[57],c[8],c[9],es[2],ec[2]);
fa fe3(p[23],p[30],p[37],es[3],ec[3]);
fa fe4(p[44],p[51],p[58],es[4],ec[4]);
fa fe5(p[31],p[38],p[45],es[5],ec[5]);
fa fe6(p[39],p[46],p[53],es[6],ec[6]);
fa fe7(p[47],p[54],p[61],es[7],ec[7]);
fa fe8(es[0],es[1],es[2],es[8],ec[8]);
fa fe9(ec[0],ec[1],ec[2],es[9],ec[9]);
fa fe10(ec[3],ec[4],es[5],es[10],ec[10]);
fa fe11(ec[5],es[6],p[60],es[11],ec[11]);
fa fe12(ec[7],p[55],p[62],es[12],ec[12]);
fa fe13(ec[8],es[9],es[3],es[13],ec[13]);
fa fe14(ec[9],es[10],p[52],es[14],ec[14]);
fa fe15(ec[11],ec[6],es[7],es[15],ec[15]);
fa fe16(ec[13],es[14],p[59],es[16],ec[16]);
fa fe17(ec[14],ec[10],es[11],es[17],ec[17]);
// final ripple adder
fa ff8(es[8],c[23],c[35],es[18],ec[18]);
fa ff9(es[13],es[4],ec[18],es[19],ec[19]);
fa ff10(es[16],ec[19],1'b0,es[20],ec[20]);
fa ff11(ec[16],es[17],ec[20],es[21],ec[21]);
fa ff12(ec[17],es[15],ec[21],es[22],ec[22]);
fa ff13(ec[15],es[12],ec[22],es[23],ec[23]);
fa ff14(ec[12],p[63],ec[23],es[24],ec[24]);

// ---------------- Outputs ----------------
assign Out[0] = p[0];
assign Out[1] = s[0];
assign Out[2] = s[18];
assign Out[3] = s[31];
assign Out[4] = s[32];
assign Out[5] = s[33];
assign Out[6] = s[34];
assign Out[7] = s[35];
assign Out[8] = es[18];
assign Out[9] = es[19];
assign Out[10] = es[20];
assign Out[11] = es[21];
assign Out[12] = es[22];
assign Out[13] = es[23];
assign Out[14] = es[24];
assign Out[15] = ec[24];

endmodule
