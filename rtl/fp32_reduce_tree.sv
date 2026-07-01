// SPDX-License-Identifier: GPL-2.0-only

`timescale 1ns/1ps

module fp32_reduce_tree #(
    parameter int N = 256
) (
    input  logic        clk,
    input  logic        mode,
    input  logic [31:0] din [0:N-1],
    output logic [31:0] dout
);

    localparam int LEVELS = $clog2(N);

    logic [31:0] lvl [0:LEVELS][0:N-1];

    genvar l, k;
    generate

        for (k = 0; k < N; k = k + 1) begin : g_in
            assign lvl[0][k] = din[k];
        end

        for (l = 0; l < LEVELS; l = l + 1) begin : g_lvl
            localparam int NXT = (N >> l) >> 1;
            for (k = 0; k < NXT; k = k + 1) begin : g_node
                fp32_addmax u_node (
                    .clk  (clk),
                    .mode (mode),
                    .a    (lvl[l][2*k]),
                    .b    (lvl[l][2*k + 1]),
                    .y    (lvl[l+1][k])
                );
            end
        end
    endgenerate

    assign dout = lvl[LEVELS][0];

endmodule
