// SPDX-License-Identifier: GPL-2.0-only

`timescale 1ns/1ps

module mmio_dispatch (
    input  logic                       aclk,
    input  logic                       aresetn,

    input  logic [31:0]                s_axil_awaddr,
    input  logic [2:0]                 s_axil_awprot,
    input  logic                       s_axil_awvalid,
    output logic                       s_axil_awready,
    input  logic [31:0]                s_axil_wdata,
    input  logic [3:0]                 s_axil_wstrb,
    input  logic                       s_axil_wvalid,
    output logic                       s_axil_wready,
    output logic [1:0]                 s_axil_bresp,
    output logic                       s_axil_bvalid,
    input  logic                       s_axil_bready,
    input  logic [31:0]                s_axil_araddr,
    input  logic [2:0]                 s_axil_arprot,
    input  logic                       s_axil_arvalid,
    output logic                       s_axil_arready,
    output logic [31:0]                s_axil_rdata,
    output logic [1:0]                 s_axil_rresp,
    output logic                       s_axil_rvalid,
    input  logic                       s_axil_rready,

    output logic [2:0]                 acc_start,
    output logic [2:0]                 acc_opcode,
    output logic [1:0]                 acc_rd,
    output logic [1:0]                 acc_rs1,
    output logic [1:0]                 acc_rs2,
    output logic [31:0]                acc_mem_addr,

    input  logic [2:0]                 acc_done,

    input  logic [31:0]                acc_result0,
    input  logic [31:0]                acc_result1,
    input  logic [31:0]                acc_result2
);

    logic [31:0] ctrl_q,     ctrl_next;
    logic [31:0] addr_q,     addr_next;

    typedef enum logic [2:0] {
        S_IDLE,
        S_WR_RESP,
        S_TRIGGER,
        S_WAIT_DONE,
        S_RD_RESP
    } state_e;

    state_e state, state_next;

    logic [1:0] sel_q,      sel_next;

    wire aw_w_present = s_axil_awvalid && s_axil_wvalid;
    wire is_ctrl_wr   = (s_axil_awaddr[2] == 1'b0);
    wire is_addr_wr   = (s_axil_awaddr[2] == 1'b1);

    always_comb begin

        state_next = state;
        ctrl_next  = ctrl_q;
        addr_next  = addr_q;
        sel_next   = sel_q;

        s_axil_awready = 1'b0;
        s_axil_wready  = 1'b0;
        s_axil_bvalid  = 1'b0;
        s_axil_bresp   = 2'b00;

        s_axil_arready = 1'b0;
        s_axil_rvalid  = 1'b0;
        s_axil_rdata   = 32'd0;
        s_axil_rresp   = 2'b00;

        acc_start    = 3'b000;
        acc_opcode   = {ctrl_q[21], ctrl_q[29:28]};
        acc_rd       = ctrl_q[27:26];
        acc_rs1      = ctrl_q[25:24];
        acc_rs2      = ctrl_q[23:22];
        acc_mem_addr = addr_q;

        unique case (state)

            S_IDLE: begin
                if (aw_w_present) begin
                    s_axil_awready = 1'b1;
                    s_axil_wready  = 1'b1;
                    if (is_ctrl_wr)      ctrl_next = s_axil_wdata;
                    else  addr_next = s_axil_wdata;
                    state_next = S_WR_RESP;
                end else if (s_axil_arvalid) begin
                    s_axil_arready = 1'b1;

                    sel_next   = ctrl_q[31:30];
                    state_next = S_TRIGGER;
                end
            end

            S_WR_RESP: begin
                s_axil_bvalid = 1'b1;
                if (s_axil_bready) state_next = S_IDLE;
            end

            S_TRIGGER: begin
                unique case (sel_q)
                    2'd0: begin acc_start = 3'b001; state_next = S_WAIT_DONE; end
                    2'd1: begin acc_start = 3'b010; state_next = S_WAIT_DONE; end
                    2'd2: begin acc_start = 3'b100; state_next = S_WAIT_DONE; end
                    2'd3: begin          state_next = S_RD_RESP;   end
                endcase
            end

            S_WAIT_DONE: begin
                unique case (sel_q)
                    2'd0:    if (acc_done[0]) state_next = S_RD_RESP;
                    2'd1:    if (acc_done[1]) state_next = S_RD_RESP;
                    2'd2:    if (acc_done[2]) state_next = S_RD_RESP;
                    default: state_next = S_RD_RESP;
                endcase
            end

            S_RD_RESP: begin
                s_axil_rvalid = 1'b1;
                unique case (sel_q)
                    2'd0:    s_axil_rdata = acc_result0;
                    2'd1:    s_axil_rdata = acc_result1;
                    2'd2:    s_axil_rdata = acc_result2;
                    default: s_axil_rdata = 32'd0;
                endcase
                if (s_axil_rready) state_next = S_IDLE;
            end

            default: state_next = S_IDLE;
        endcase
    end

    always_ff @(posedge aclk) begin
        if (!aresetn) begin
            state  <= S_IDLE;
            ctrl_q <= 32'd0;
            addr_q <= 32'd0;
            sel_q  <= 2'd0;
        end else begin
            state  <= state_next;
            ctrl_q <= ctrl_next;
            addr_q <= addr_next;
            sel_q  <= sel_next;
        end
    end

endmodule
