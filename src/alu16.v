// ==========================================================
// 1. ARITHMETIC MODULE (Addition & Subtraction)
// ==========================================================
module alu_arithmetic (
    input  [15:0] A,
    input  [15:0] B,
    input         sub_ctrl,
    output [15:0] sum_out,
    output        carry_out,
    output        overflow
);
    wire [15:0] b_modifier;

    assign b_modifier = B ^ {16{sub_ctrl}};
    assign {carry_out, sum_out} = A + b_modifier + sub_ctrl;

    assign overflow = (A[15] == b_modifier[15]) && (sum_out[15] != A[15]);

endmodule


// ==========================================================
// 2. BOOLEAN MODULE (Bitwise Logic)
// ==========================================================
module alu_boolean (
    input  [15:0] a,
    input  [15:0] b,
    input  [1:0]  logic_sel,
    output reg [15:0] logic_out
);

    always @(*) begin
        case(logic_sel)
            2'b00: logic_out = a & b;
            2'b01: logic_out = a | b;
            2'b10: logic_out = a ^ b;
            2'b11: logic_out = ~(a | b);
            default: logic_out = 16'b0;
        endcase
    end

endmodule


// ==========================================================
// 3. COMPARE MODULE
// ==========================================================
module alu_compare (
    input [15:0] a,
    input [15:0] b,
    input [15:0] sub_result,
    input        overflow,
    input [1:0]  cmp_sel,
    output reg   cmp_out
);

    wire negative = sub_result[15];
    wire zero     = (sub_result == 16'b0);

    always @(*) begin
        case(cmp_sel)
            2'b00: cmp_out = zero;
            2'b01: cmp_out = !zero;
            2'b10: cmp_out = negative ^ overflow;
            2'b11: cmp_out = (a < b);
            default: cmp_out = 1'b0;
        endcase
    end

endmodule


// ==========================================================
// 4. SHIFTER MODULE
// ==========================================================
module alu_shifter (
    input  signed [15:0] a,
    input  [3:0]         shamt,
    input  [1:0]         shift_op,
    output reg [15:0]    shift_out
);

    always @(*) begin
        case(shift_op)
            2'b00: shift_out = a << shamt;
            2'b01: shift_out = a >> shamt;
            2'b10: shift_out = a >>> shamt;
            default: shift_out = a;
        endcase
    end

endmodule


// ==========================================================
// 5. COMBINATIONAL CORE
// ==========================================================
module alu_top_core (
    input  [15:0] A,
    input  [15:0] B,
    input  [3:0]  ALU_Sel,
    output [15:0] ALU_Out,
    output        CarryOut,
    output        Overflow
);

    wire [15:0] arith_res, bool_res, shift_res;
    wire cmp_res;
    wire sub_signal;

    assign sub_signal = (ALU_Sel == 4'b0001) || (ALU_Sel[3:2] == 2'b11);

    alu_arithmetic arith_i (
        .A(A), .B(B),
        .sub_ctrl(sub_signal),
        .sum_out(arith_res),
        .carry_out(CarryOut),
        .overflow(Overflow)
    );

    alu_boolean bool_i (
        .a(A), .b(B),
        .logic_sel(ALU_Sel[1:0]),
        .logic_out(bool_res)
    );

    alu_shifter shift_i (
        .a(A),
        .shamt(B[3:0]),
        .shift_op(ALU_Sel[1:0]),
        .shift_out(shift_res)
    );

    alu_compare comp_i (
        .a(A), .b(B),
        .sub_result(arith_res),
        .overflow(Overflow),
        .cmp_sel(ALU_Sel[1:0]),
        .cmp_out(cmp_res)
    );

    reg [15:0] result_mux;

    always @(*) begin
        case(ALU_Sel[3:2])
            2'b00: result_mux = arith_res;
            2'b01: result_mux = bool_res;
            2'b10: result_mux = shift_res;
            2'b11: result_mux = {15'b0, cmp_res};
            default: result_mux = 16'b0;
        endcase
    end

    assign ALU_Out = result_mux;

endmodule


// ==========================================================
// 6. REGISTERED TOP LEVEL
// ==========================================================
module alu_registered (

    input         clk,
    input         rst_n,

    input  [15:0] A_in,
    input  [15:0] B_in,
    input  [3:0]  ALU_Sel_in,

    output reg [15:0] ALU_Out_reg,
    output reg        CarryOut_reg,
    output reg        Overflow_reg
);

    wire [15:0] w_alu_out;
    wire w_carry, w_ovr;

    reg [15:0] r_a, r_b;
    reg [3:0]  r_sel;

    alu_top_core core (
        .A(r_a),
        .B(r_b),
        .ALU_Sel(r_sel),
        .ALU_Out(w_alu_out),
        .CarryOut(w_carry),
        .Overflow(w_ovr)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            r_a <= 16'h0;
            r_b <= 16'h0;
            r_sel <= 4'h0;
            ALU_Out_reg <= 16'h0;
            CarryOut_reg <= 1'b0;
            Overflow_reg <= 1'b0;
        end
        else begin
            r_a <= A_in;
            r_b <= B_in;
            r_sel <= ALU_Sel_in;
            ALU_Out_reg <= w_alu_out;
            CarryOut_reg <= w_carry;
            Overflow_reg <= w_ovr;
        end
    end

endmodule
