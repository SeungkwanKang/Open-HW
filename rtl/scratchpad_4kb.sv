// SPDX-License-Identifier: GPL-2.0-only

`timescale 1ns/1ps

module scratchpad_4kb (
    input  logic        clk,

    input  logic        wr_en,
    input  logic [9:0]  wr_addr,
    input  logic [31:0] wr_data,

    input  logic        rd_en,
    input  logic [9:0]  rd_addr,
    output logic [31:0] rd_data
);

    (* ram_style = "block" *) logic [31:0] mem [0:1023];

    always_ff @(posedge clk) begin
        if (wr_en) mem[wr_addr] <= wr_data;
    end

    always_ff @(posedge clk) begin
        if (rd_en) rd_data <= mem[rd_addr];
    end

endmodule
