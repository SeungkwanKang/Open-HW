// SPDX-License-Identifier: GPL-2.0-only

`timescale 1ns/1ps

module fp32_addmax (
    input  logic        clk,
    input  logic        mode,
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic [31:0] y
);

    logic [31:0] a_q, b_q;
    logic        mode_q;
    always_ff @(posedge clk) begin
        a_q    <= a;
        b_q    <= b;
        mode_q <= mode;
    end

    wire        sa = a_q[31];
    wire        sb = b_q[31];
    wire [7:0]  ea = a_q[30:23];
    wire [7:0]  eb = b_q[30:23];

    wire        a_zero = (ea == 8'd0);
    wire        b_zero = (eb == 8'd0);
    wire [23:0] ma     = a_zero ? 24'd0 : {1'b1, a_q[22:0]};
    wire [23:0] mb     = b_zero ? 24'd0 : {1'b1, b_q[22:0]};

    wire        a_inf  = (ea == 8'hFF) && (a_q[22:0] == 23'd0);
    wire        b_inf  = (eb == 8'hFF) && (b_q[22:0] == 23'd0);
    wire        a_nan  = (ea == 8'hFF) && (a_q[22:0] != 23'd0);
    wire        b_nan  = (eb == 8'hFF) && (b_q[22:0] != 23'd0);

    wire a_ge_b_mag = (ea > eb) || ((ea == eb) && (ma >= mb));
    wire mag_eq     = (ea == eb) && (ma == mb);

    wire        sign_big   = a_ge_b_mag ? sa : sb;
    wire [7:0]  exp_big    = a_ge_b_mag ? ea : eb;
    wire [23:0] mant_big   = a_ge_b_mag ? ma : mb;
    wire [23:0] mant_small = a_ge_b_mag ? mb : ma;
    wire [7:0]  shamt      = a_ge_b_mag ? (ea - eb) : (eb - ea);

    wire [26:0] mb_ext = {mant_big,   3'b000};
    wire [26:0] ms_ext = {mant_small, 3'b000};

    logic [26:0] ms_shifted;
    logic        sticky_shifted;
    always_comb begin
        if (shamt == 8'd0) begin
            ms_shifted     = ms_ext;
            sticky_shifted = 1'b0;
        end else if (shamt >= 8'd27) begin
            ms_shifted     = 27'd0;
            sticky_shifted = |ms_ext;
        end else begin
            ms_shifted     = ms_ext >> shamt;
            sticky_shifted = |(ms_ext & ((27'd1 << shamt) - 27'd1));
        end
    end

    wire [26:0] ms_aligned = {ms_shifted[26:1], ms_shifted[0] | sticky_shifted};

    wire op_sub = sa ^ sb;

    wire both_zero  = a_zero & b_zero;
    wire a_le_b_mag = mag_eq | ~a_ge_b_mag;
    wire a_ge_b_val =
            both_zero    ? 1'b1        :
            (sa != sb)   ? (sa == 1'b0):
            (sa == 1'b0) ? a_ge_b_mag  :
                           a_le_b_mag;

    wire [31:0] a_flushed = a_zero ? {sa, 31'b0} : a_q;
    wire [31:0] b_flushed = b_zero ? {sb, 31'b0} : b_q;
    wire [31:0] max_pick  = a_ge_b_val ? a_flushed : b_flushed;
    wire [31:0] max_s0    = (a_nan | b_nan) ? 32'h7FC00000 : max_pick;

    logic [26:0] r1_mb, r1_ms;
    logic [7:0]  r1_exp_big;
    logic        r1_sign_big, r1_op_sub;
    logic        r1_a_zero, r1_b_zero, r1_a_inf, r1_b_inf, r1_a_nan, r1_b_nan;
    logic        r1_sa, r1_sb;
    logic [31:0] r1_max;
    logic        r1_mode;

    always_ff @(posedge clk) begin
        r1_mb       <= mb_ext;
        r1_ms       <= ms_aligned;
        r1_exp_big  <= exp_big;
        r1_sign_big <= sign_big;
        r1_op_sub   <= op_sub;
        r1_a_zero   <= a_zero;
        r1_b_zero   <= b_zero;
        r1_a_inf    <= a_inf;
        r1_b_inf    <= b_inf;
        r1_a_nan    <= a_nan;
        r1_b_nan    <= b_nan;
        r1_sa       <= sa;
        r1_sb       <= sb;
        r1_max      <= max_s0;
        r1_mode     <= mode_q;
    end

    logic [27:0] sum_ext;
    always_comb begin
        if (r1_op_sub)
            sum_ext = {1'b0, r1_mb} - {1'b0, r1_ms};
        else
            sum_ext = {1'b0, r1_mb} + {1'b0, r1_ms};
    end

    logic [5:0] lzc;
    always_comb begin
        casez (sum_ext[26:0])
            27'b1??????????????????????????: lzc = 6'd0;
            27'b01?????????????????????????: lzc = 6'd1;
            27'b001????????????????????????: lzc = 6'd2;
            27'b0001???????????????????????: lzc = 6'd3;
            27'b00001??????????????????????: lzc = 6'd4;
            27'b000001?????????????????????: lzc = 6'd5;
            27'b0000001????????????????????: lzc = 6'd6;
            27'b00000001???????????????????: lzc = 6'd7;
            27'b000000001??????????????????: lzc = 6'd8;
            27'b0000000001?????????????????: lzc = 6'd9;
            27'b00000000001????????????????: lzc = 6'd10;
            27'b000000000001???????????????: lzc = 6'd11;
            27'b0000000000001??????????????: lzc = 6'd12;
            27'b00000000000001?????????????: lzc = 6'd13;
            27'b000000000000001????????????: lzc = 6'd14;
            27'b0000000000000001???????????: lzc = 6'd15;
            27'b00000000000000001??????????: lzc = 6'd16;
            27'b000000000000000001?????????: lzc = 6'd17;
            27'b0000000000000000001????????: lzc = 6'd18;
            27'b00000000000000000001???????: lzc = 6'd19;
            27'b000000000000000000001??????: lzc = 6'd20;
            27'b0000000000000000000001?????: lzc = 6'd21;
            27'b00000000000000000000001????: lzc = 6'd22;
            27'b000000000000000000000001???: lzc = 6'd23;
            27'b0000000000000000000000001??: lzc = 6'd24;
            27'b00000000000000000000000001?: lzc = 6'd25;
            27'b000000000000000000000000001: lzc = 6'd26;
            default:                          lzc = 6'd27;
        endcase
    end

    logic [27:0] mant_norm;
    logic [9:0]  exp_norm;
    always_comb begin
        if (sum_ext[27]) begin
            mant_norm    = {1'b0, sum_ext[27:1]};
            mant_norm[0] = mant_norm[0] | sum_ext[0];
            exp_norm     = {2'd0, r1_exp_big} + 10'd1;
        end else if (r1_op_sub && lzc < 6'd27) begin
            if ({2'd0, lzc} >= {2'd0, r1_exp_big}) begin
                mant_norm = 28'd0;
                exp_norm  = 10'd0;
            end else begin
                mant_norm = {1'b0, sum_ext[26:0]} << lzc;
                exp_norm  = {2'd0, r1_exp_big} - {4'd0, lzc};
            end
        end else if (r1_op_sub) begin
            mant_norm = 28'd0;
            exp_norm  = 10'd0;
        end else begin
            mant_norm = {1'b0, sum_ext[26:0]};
            exp_norm  = {2'd0, r1_exp_big};
        end
    end

    wire round_up = mant_norm[2] &
                    (mant_norm[3] | mant_norm[1] | mant_norm[0]);
    wire [24:0] mant_round = {1'b0, mant_norm[26:3]} + {24'd0, round_up};

    logic [23:0] mant_final;
    logic [9:0]  exp_final;
    always_comb begin
        if (mant_round[24]) begin
            mant_final = mant_round[24:1];
            exp_final  = exp_norm + 10'd1;
        end else begin
            mant_final = mant_round[23:0];
            exp_final  = exp_norm;
        end
    end

    wire res_zero_now = (mant_final == 24'd0);

    logic [23:0] r2_mant;
    logic [9:0]  r2_exp;
    logic        r2_sign;
    logic        r2_a_zero, r2_b_zero, r2_a_inf, r2_b_inf, r2_a_nan, r2_b_nan;
    logic        r2_op_sub, r2_res_zero;
    logic        r2_sa, r2_sb;
    logic [31:0] r2_max;
    logic        r2_mode;

    always_ff @(posedge clk) begin
        r2_mant     <= mant_final;
        r2_exp      <= exp_final;
        r2_sign     <= r1_sign_big;
        r2_a_zero   <= r1_a_zero;
        r2_b_zero   <= r1_b_zero;
        r2_a_inf    <= r1_a_inf;
        r2_b_inf    <= r1_b_inf;
        r2_a_nan    <= r1_a_nan;
        r2_b_nan    <= r1_b_nan;
        r2_op_sub   <= r1_op_sub;
        r2_res_zero <= res_zero_now;
        r2_sa       <= r1_sa;
        r2_sb       <= r1_sb;
        r2_max      <= r1_max;
        r2_mode     <= r1_mode;
    end

    logic [31:0] result;
    always_comb begin
        if (r2_a_nan || r2_b_nan ||
            (r2_a_inf && r2_b_inf && r2_op_sub)) begin
            result = 32'h7FC00000;
        end else if (r2_a_inf) begin
            result = {r2_sa, 8'hFF, 23'd0};
        end else if (r2_b_inf) begin
            result = {r2_sb, 8'hFF, 23'd0};
        end else if (r2_exp >= 10'd255) begin
            result = {r2_sign, 8'hFF, 23'd0};
        end else if (r2_res_zero) begin
            if (r2_a_zero && r2_b_zero)
                result = {r2_sa & r2_sb, 31'd0};
            else
                result = 32'd0;
        end else if (r2_exp == 10'd0) begin
            result = {r2_sign, 31'd0};
        end else begin
            result = {r2_sign, r2_exp[7:0], r2_mant[22:0]};
        end
    end

    logic [31:0] r3_y;
    always_ff @(posedge clk) r3_y <= r2_mode ? r2_max : result;
    assign y = r3_y;

endmodule
