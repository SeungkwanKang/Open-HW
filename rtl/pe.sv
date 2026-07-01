// SPDX-License-Identifier: GPL-2.0-only

`timescale 1ns/1ps

module pe (
    input  logic        clk,
    input  logic        rst_n,

    input  logic        load_en,
    input  logic [31:0] load_data,
    input  logic        copy_en,
    input  logic        add_wb,
    input  logic        cmp_wb,
    input  logic        red_wb,
    input  logic [31:0] red_data,

    input  logic [1:0]  rd,
    input  logic [1:0]  rs1,
    input  logic [1:0]  rs2,
    input  logic [1:0]  rsel,

    output logic [31:0] reg0_out,
    output logic [31:0] rsel_out
);

    logic [31:0] regs [0:3];

    logic [31:0] add_y;
    fp32_add u_add (
        .clk (clk),
        .a   (regs[rs1]),
        .b   (regs[rs2]),
        .y   (add_y)
    );

    logic gt;
    fp32_gt u_gt (
        .a  (regs[rs1]),
        .b  (regs[rs2]),
        .gt (gt)
    );

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            regs[0] <= 32'd0;
            regs[1] <= 32'd0;
            regs[2] <= 32'd0;
            regs[3] <= 32'd0;
        end else begin
            if (load_en)
                regs[0] <= load_data;
            else if (copy_en)
                regs[rd] <= regs[rs1];
            else if (add_wb)
                regs[rd] <= add_y;
            else if (cmp_wb)
                regs[rd] <= gt ? 32'd1 : 32'd0;
            else if (red_wb)
                regs[rd] <= red_data;
        end
    end

    assign reg0_out = regs[0];
    assign rsel_out = regs[rsel];

endmodule
