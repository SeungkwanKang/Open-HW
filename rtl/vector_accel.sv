// SPDX-License-Identifier: GPL-2.0-only

`timescale 1ns/1ps

module vector_accel #(
    parameter int    N                = 256,
    parameter [31:0] SCRATCHPAD_BASE  = 32'hC000_0000,
    parameter int    M_AXI_ID_WIDTH   = 4
) (
    input  logic                       aclk,
    input  logic                       aresetn,

    input  logic                       start,
    input  logic [2:0]                 opcode,
    input  logic [1:0]                 rd,
    input  logic [1:0]                 rs1,
    input  logic [1:0]                 rs2,
    input  logic [31:0]                mem_addr,
    output logic                       busy,
    output logic                       done,
    output logic [31:0]                result_word,

    output logic [M_AXI_ID_WIDTH-1:0]  m_axi_awid,
    output logic [31:0]                m_axi_awaddr,
    output logic [7:0]                 m_axi_awlen,
    output logic [2:0]                 m_axi_awsize,
    output logic [1:0]                 m_axi_awburst,
    output logic                       m_axi_awlock,
    output logic [3:0]                 m_axi_awcache,
    output logic [2:0]                 m_axi_awprot,
    output logic [3:0]                 m_axi_awqos,
    output logic                       m_axi_awvalid,
    input  logic                       m_axi_awready,
    output logic [31:0]                m_axi_wdata,
    output logic [3:0]                 m_axi_wstrb,
    output logic                       m_axi_wlast,
    output logic                       m_axi_wvalid,
    input  logic                       m_axi_wready,
    input  logic [M_AXI_ID_WIDTH-1:0]  m_axi_bid,
    input  logic [1:0]                 m_axi_bresp,
    input  logic                       m_axi_bvalid,
    output logic                       m_axi_bready,
    output logic [M_AXI_ID_WIDTH-1:0]  m_axi_arid,
    output logic [31:0]                m_axi_araddr,
    output logic [7:0]                 m_axi_arlen,
    output logic [2:0]                 m_axi_arsize,
    output logic [1:0]                 m_axi_arburst,
    output logic                       m_axi_arlock,
    output logic [3:0]                 m_axi_arcache,
    output logic [2:0]                 m_axi_arprot,
    output logic [3:0]                 m_axi_arqos,
    output logic                       m_axi_arvalid,
    input  logic                       m_axi_arready,
    input  logic [M_AXI_ID_WIDTH-1:0]  m_axi_rid,
    input  logic [31:0]                m_axi_rdata,
    input  logic [1:0]                 m_axi_rresp,
    input  logic                       m_axi_rlast,
    input  logic                       m_axi_rvalid,
    output logic                       m_axi_rready
);

    localparam int IDXW   = $clog2(N + 1);
    localparam int PEIDXW = $clog2(N);

    localparam int RED_LEVELS = $clog2(N);
    localparam int RED_LAT    = RED_LEVELS * 4;
    localparam int REDCW      = $clog2(RED_LAT + 1);

    localparam int NUMWORDS = (N + 31) / 32;

    logic [2:0]        op_q,        op_next;
    logic [1:0]        rd_q,        rd_next;
    logic [1:0]        rs1_q,       rs1_next;
    logic [1:0]        rs2_q,       rs2_next;
    logic [31:0]       addr_q,      addr_next;
    logic              is_bram_q,   is_bram_next;
    logic [IDXW-1:0]   idx_q,       idx_next;
    logic [2:0]        add_cnt_q,   add_cnt_next;
    logic [REDCW-1:0]  red_cnt_q,   red_cnt_next;
    logic [31:0]       result_q,    result_next;

    logic         pe_load_en_arr   [0:N-1];
    logic [31:0]  pe_load_data_arr [0:N-1];
    logic         pe_copy_en_bc;
    logic         pe_add_wb_bc;
    logic         pe_cmp_wb_bc;
    logic         pe_red_wb_bc;
    logic [31:0]  pe_red_data_bc;
    logic [31:0]  pe_reg0          [0:N-1];
    logic [31:0]  pe_rsel          [0:N-1];

    genvar gi;
    generate
        for (gi = 0; gi < N; gi = gi + 1) begin : g_pe
            pe u_pe (
                .clk      (aclk),
                .rst_n    (aresetn),
                .load_en  (pe_load_en_arr[gi]),
                .load_data(pe_load_data_arr[gi]),
                .copy_en  (pe_copy_en_bc),
                .add_wb   (pe_add_wb_bc),
                .cmp_wb   (pe_cmp_wb_bc),
                .red_wb   (pe_red_wb_bc),
                .red_data (pe_red_data_bc),
                .rd       (rd_q),
                .rs1      (rs1_q),
                .rs2      (rs2_q),
                .rsel     (rs1_q),
                .reg0_out (pe_reg0[gi]),
                .rsel_out (pe_rsel[gi])
            );
        end
    endgenerate

    logic [31:0] red_result;
    fp32_reduce_tree #(.N(N)) u_tree (
        .clk  (aclk),
        .mode (op_q[0]),
        .din  (pe_rsel),
        .dout (red_result)
    );

    logic [N-1:0] bitmap;
    always_comb begin
        for (int i = 0; i < N; i++)
            bitmap[i] = |pe_rsel[i];
    end

    localparam int BMW = NUMWORDS * 32;
    logic [BMW-1:0] bitmap_ext;
    always_comb begin
        bitmap_ext              = '0;
        bitmap_ext[N-1:0]       = bitmap;
    end

    logic        spad_wr_en;
    logic [9:0]  spad_wr_addr;
    logic [31:0] spad_wr_data;
    logic        spad_rd_en;
    logic [9:0]  spad_rd_addr;
    logic [31:0] spad_rd_data;

    scratchpad_4kb u_spad (
        .clk    (aclk),
        .wr_en  (spad_wr_en),
        .wr_addr(spad_wr_addr),
        .wr_data(spad_wr_data),
        .rd_en  (spad_rd_en),
        .rd_addr(spad_rd_addr),
        .rd_data(spad_rd_data)
    );

    wire [9:0] spad_offset = addr_q[11:2];

    wire [PEIDXW-1:0] pe_idx      = idx_q[PEIDXW-1:0];
    wire [IDXW-1:0]   idx_minus_1 = idx_q - 1'b1;
    wire [PEIDXW-1:0] pe_idx_prev = idx_minus_1[PEIDXW-1:0];

    typedef enum logic [3:0] {
        S_IDLE,
        S_LOAD_BRAM,
        S_LOAD_DRAM_AR,
        S_LOAD_DRAM_R,
        S_STORE_BRAM,
        S_STORE_DRAM_AW,
        S_STORE_DRAM_W,
        S_STORE_DRAM_B,
        S_COPY,
        S_ADD,
        S_CMP,
        S_REDUCE,
        S_BITMAP,
        S_DONE
    } state_e;

    state_e state, state_next;

    always_comb begin

        state_next   = state;
        op_next      = op_q;
        rd_next      = rd_q;
        rs1_next     = rs1_q;
        rs2_next     = rs2_q;
        addr_next    = addr_q;
        is_bram_next = is_bram_q;
        idx_next     = idx_q;
        add_cnt_next = add_cnt_q;
        red_cnt_next = red_cnt_q;
        result_next  = result_q;

        for (int i = 0; i < N; i++) begin
            pe_load_en_arr[i]   = 1'b0;
            pe_load_data_arr[i] = 32'd0;
        end
        pe_copy_en_bc  = 1'b0;
        pe_add_wb_bc   = 1'b0;
        pe_cmp_wb_bc   = 1'b0;
        pe_red_wb_bc   = 1'b0;
        pe_red_data_bc = red_result;

        spad_wr_en   = 1'b0;
        spad_wr_addr = 10'd0;
        spad_wr_data = 32'd0;
        spad_rd_en   = 1'b0;
        spad_rd_addr = 10'd0;

        m_axi_awid    = '0;
        m_axi_awaddr  = addr_q;
        m_axi_awlen   = 8'(N - 1);
        m_axi_awsize  = 3'd2;
        m_axi_awburst = 2'b01;
        m_axi_awlock  = 1'b0;
        m_axi_awcache = 4'b0011;
        m_axi_awprot  = 3'b000;
        m_axi_awqos   = 4'b0000;
        m_axi_awvalid = 1'b0;

        m_axi_wdata   = pe_reg0[pe_idx];
        m_axi_wstrb   = 4'b1111;
        m_axi_wlast   = 1'b0;
        m_axi_wvalid  = 1'b0;

        m_axi_bready  = 1'b0;

        m_axi_arid    = '0;
        m_axi_araddr  = addr_q;
        m_axi_arlen   = 8'(N - 1);
        m_axi_arsize  = 3'd2;
        m_axi_arburst = 2'b01;
        m_axi_arlock  = 1'b0;
        m_axi_arcache = 4'b0011;
        m_axi_arprot  = 3'b000;
        m_axi_arqos   = 4'b0000;
        m_axi_arvalid = 1'b0;

        m_axi_rready  = 1'b0;

        unique case (state)

            S_IDLE: begin
                if (start) begin
                    op_next      = opcode;
                    rd_next      = rd;
                    rs1_next     = rs1;
                    rs2_next     = rs2;
                    addr_next    = mem_addr;
                    is_bram_next = (mem_addr[31:12] == SCRATCHPAD_BASE[31:12]);
                    idx_next     = '0;
                    add_cnt_next = 3'd0;
                    red_cnt_next = '0;
                    result_next  = 32'd0;
                    unique case (opcode)
                        3'b000: state_next =
                            (mem_addr[31:12] == SCRATCHPAD_BASE[31:12])
                                ? S_LOAD_BRAM : S_LOAD_DRAM_AR;
                        3'b001: state_next = S_COPY;
                        3'b010: state_next = S_ADD;
                        3'b011: state_next =
                            (mem_addr[31:12] == SCRATCHPAD_BASE[31:12])
                                ? S_STORE_BRAM : S_STORE_DRAM_AW;
                        3'b100: state_next = S_REDUCE;
                        3'b101: state_next = S_REDUCE;
                        3'b110: state_next = S_CMP;
                        3'b111: state_next = S_BITMAP;
                    endcase
                end
            end

            S_LOAD_BRAM: begin

                if (idx_q < IDXW'(N)) begin
                    spad_rd_en   = 1'b1;

                    spad_rd_addr = spad_offset + 10'(idx_q);
                    idx_next     = idx_q + 1'b1;
                end

                if (idx_q != IDXW'(0)) begin
                    pe_load_en_arr[pe_idx_prev]   = 1'b1;
                    pe_load_data_arr[pe_idx_prev] = spad_rd_data;
                end

                if (idx_q == IDXW'(N)) begin
                    state_next = S_DONE;
                end
            end

            S_LOAD_DRAM_AR: begin
                m_axi_arvalid = 1'b1;
                if (m_axi_arready) begin
                    idx_next   = '0;
                    state_next = S_LOAD_DRAM_R;
                end
            end
            S_LOAD_DRAM_R: begin
                m_axi_rready = 1'b1;
                if (m_axi_rvalid) begin
                    pe_load_en_arr[pe_idx]   = 1'b1;
                    pe_load_data_arr[pe_idx] = m_axi_rdata;
                    idx_next                 = idx_q + 1'b1;
                    if (m_axi_rlast) state_next = S_DONE;
                end
            end

            S_STORE_BRAM: begin
                spad_wr_en   = 1'b1;
                spad_wr_addr = spad_offset + 10'(idx_q);
                spad_wr_data = pe_reg0[pe_idx];
                idx_next     = idx_q + 1'b1;
                if (idx_q == IDXW'(N - 1)) state_next = S_DONE;
            end

            S_STORE_DRAM_AW: begin
                m_axi_awvalid = 1'b1;
                if (m_axi_awready) begin
                    idx_next   = '0;
                    state_next = S_STORE_DRAM_W;
                end
            end
            S_STORE_DRAM_W: begin
                m_axi_wvalid = 1'b1;
                m_axi_wdata  = pe_reg0[pe_idx];
                m_axi_wlast  = (idx_q == IDXW'(N - 1));
                if (m_axi_wready) begin
                    idx_next = idx_q + 1'b1;
                    if (idx_q == IDXW'(N - 1)) state_next = S_STORE_DRAM_B;
                end
            end
            S_STORE_DRAM_B: begin
                m_axi_bready = 1'b1;
                if (m_axi_bvalid) state_next = S_DONE;
            end

            S_COPY: begin
                pe_copy_en_bc = 1'b1;
                state_next    = S_DONE;
            end

            S_ADD: begin
                add_cnt_next = add_cnt_q + 3'd1;
                if (add_cnt_q == 3'd4) begin
                    pe_add_wb_bc = 1'b1;
                    state_next   = S_DONE;
                end
            end

            S_CMP: begin
                pe_cmp_wb_bc = 1'b1;
                state_next   = S_DONE;
            end

            S_REDUCE: begin
                red_cnt_next = red_cnt_q + 1'b1;
                if (red_cnt_q == REDCW'(RED_LAT)) begin
                    pe_red_wb_bc = 1'b1;
                    state_next   = S_DONE;
                end
            end

            S_BITMAP: begin
                for (int j = 0; j < NUMWORDS; j++) begin
                    pe_load_en_arr[j]   = 1'b1;
                    pe_load_data_arr[j] = bitmap_ext[32*j +: 32];
                end
                result_next = bitmap_ext[31:0];
                state_next  = S_DONE;
            end

            S_DONE: begin
                state_next = S_IDLE;
            end

            default: state_next = S_IDLE;
        endcase
    end

    always_ff @(posedge aclk) begin
        if (!aresetn) begin
            state     <= S_IDLE;
            op_q      <= 3'b000;
            rd_q      <= 2'b00;
            rs1_q     <= 2'b00;
            rs2_q     <= 2'b00;
            addr_q    <= 32'd0;
            is_bram_q <= 1'b0;
            idx_q     <= '0;
            add_cnt_q <= 3'd0;
            red_cnt_q <= '0;
            result_q  <= 32'd0;
        end else begin
            state     <= state_next;
            op_q      <= op_next;
            rd_q      <= rd_next;
            rs1_q     <= rs1_next;
            rs2_q     <= rs2_next;
            addr_q    <= addr_next;
            is_bram_q <= is_bram_next;
            idx_q     <= idx_next;
            add_cnt_q <= add_cnt_next;
            red_cnt_q <= red_cnt_next;
            result_q  <= result_next;
        end
    end

    assign busy        = (state != S_IDLE);
    assign done        = (state == S_DONE);
    assign result_word = result_q;

endmodule
