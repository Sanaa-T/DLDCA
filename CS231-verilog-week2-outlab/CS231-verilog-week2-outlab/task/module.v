module getNextState (
    input [2:0] currentState,
    output [2:0] nextState
);

assign nextState=currentState+1'b1;

endmodule

module threeBitCounter (
    input clk,
    input reset,
    output reg [2:0] count  
);
wire [2:0] n;
getNextState g(
    .currentState(count),
    .nextState(n)
);
    always @(posedge clk) begin
        if (reset)
            count<=3'b000;
        else
            count<=n;
    end
endmodule

module counterToLights (
    input [2:0] count,
    output [2:0] rgb
);
assign rgb[0]=(count[1])&(~count[0])|(count[2])&(~count[1])&(count[0])|(~count[2])&(~count[1])&(~count[0]);
assign rgb[1]=(~count[2])&(~count[1])|(~count[2])&(count[1])&(~count[0])|(count[2])&(~count[1])&(~count[0]);
assign rgb[2]=(count[2])&(~count[1])|(~count[2])&(~count[1])&(~count[0])|(~count[2])&(count[1])&(count[0]);
endmodule

module rgbLighter (
    input clk,
    input reset,
    output reg [2:0] rgb
);
wire [2:0] r;
wire [2:0] forcount;
threeBitCounter t(
    .clk(clk),
    .reset(reset),
    .count(forcount)
);
counterToLights c(
    .count(forcount),
    .rgb(r)
);

always @(*) begin
    rgb = r;
end

endmodule
