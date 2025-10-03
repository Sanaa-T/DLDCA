module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);

wire [63:0] ww [0:10];
wire [63:0] kk [0:10];

AddRoundKey ark(
    .currentState(plaintext),
    .roundKey(secretKey),
    .nextState(ww[0])
);

NextKey nk(
    .currentKey(secretKey),
    .nextKey(kk[0])
);

genvar j;
generate
    for (j=0;j<10;j=j+1) begin
        Round rrr(
            .currentState(ww[j]),
            .roundKey(kk[j]),
            .nextState(ww[j+1])
        );
        NextKey nn(
            .currentKey(kk[j]),
            .nextKey(kk[j+1])
        );
    end
endgenerate

assign ciphertext=ww[10];

endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
wire [63:0] tempcontaining;
wire [63:0] t2;
wire [63:0] t3;

genvar i;
generate
    for (i=0;i<63;i=i+4) begin
        SBox s(
            .in(currentState[i+3:i]),
            .out(tempcontaining[i+3:i])
        );
    end
endgenerate

ShiftRows r(
    .currentState(tempcontaining),
    .nextState(t2)
);

AddRoundKey a(
    .currentState(t2),
    .roundKey(roundKey),
    .nextState(t3)
);

assign nextState=t3;

endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);

assign out[0]=(in[3])&(in[2])&(in[1])&(in[0])|(in[3])&(~in[2])&(in[1])&(~in[0])|(in[2])&(~in[1])&(~in[0])|(in[2])&(in[1])&(~in[0])|(~in[3])&(~in[1])&(in[0]);
assign out[1]=(~in[3])&(~in[2])&(~in[1])&(~in[0])|(~in[3])&(in[2])&(in[1])&(~in[0])|(in[3])&(~in[2])&(~in[0])|(~in[1])&(in[0]);
assign out[2]=(~in[2])&(in[1])&(in[0])|(~in[3])&(~in[1])&(~in[0])|(in[3])&(~in[2])&(in[1])&(~in[0])|(in[3])&(in[2])&(~in[1])&(in[0])|(~in[3])&(in[2])&(in[1])&(~in[0])|(in[3])&(in[2])&(~in[1])&(~in[0]);
assign out[3]=(~in[3])&(~in[2])&(~in[1])&(in[0])|(~in[3])&(in[2])&(~in[1])&(~in[0])|(in[3])&(~in[2])&(~in[1])&(~in[0])|(in[3])&(~in[2])&(in[1])&(in[0])|(~in[3])&(in[2])&(in[1])|(in[3])&(in[2])&(in[0]);

endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);

assign nextKey[63:4]=currentKey[59:0];
assign nextKey[3:0]=currentKey[63:60];

endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);

assign nextState[15:0]=currentState[15:0];
assign nextState[19:16]=currentState[23:20];
assign nextState[23:20]=currentState[27:24];
assign nextState[27:24]=currentState[31:28];
assign nextState[31:28]=currentState[19:16];
assign nextState[35:32]=currentState[43:40];
assign nextState[39:36]=currentState[47:44];
assign nextState[43:40]=currentState[35:32];
assign nextState[47:44]=currentState[39:36];
assign nextState[51:48]=currentState[63:60];
assign nextState[55:52]=currentState[51:48];
assign nextState[59:56]=currentState[55:52];
assign nextState[63:60]=currentState[59:56];

endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);

assign nextState[63:0]=currentState[63:0]^roundKey[63:0];

endmodule
