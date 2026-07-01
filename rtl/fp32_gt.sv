// SPDX-License-Identifier: GPL-2.0-only

`timescale 1ns/1ps

module fp32_gt (
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic        gt
);

    wire        sa = a[31];
    wire        sb = b[31];
    wire [7:0]  ea = a[30:23];
    wire [7:0]  eb = b[30:23];

    wire        a_zero = (ea == 8'd0);
    wire        b_zero = (eb == 8'd0);
    wire [23:0] ma     = a_zero ? 24'd0 : {1'b1, a[22:0]};
    wire [23:0] mb     = b_zero ? 24'd0 : {1'b1, b[22:0]};

    wire        a_nan  = (ea == 8'hFF) && (a[22:0] != 23'd0);
    wire        b_nan  = (eb == 8'hFF) && (b[22:0] != 23'd0);

    wire        a_ge_b_mag = (ea > eb) || ((ea == eb) && (ma >= mb));
    wire        mag_eq     = (ea == eb) && (ma == mb);
    wire        both_zero  = a_zero & b_zero;

    always_comb begin
        if (a_nan || b_nan || both_zero)
            gt = 1'b0;
        else if (sa != sb)
            gt = (sa == 1'b0);
        else if (sa == 1'b0)
            gt = a_ge_b_mag & ~mag_eq;
        else
            gt = ~a_ge_b_mag;
    end

endmodule
