// SPDX-License-Identifier: GPL-2.0-only

`timescale 1ns/1ps

module mmio_dispatch_wrap (
    input  wire        aclk,
    input  wire        aresetn,

    input  wire [31:0] s_axil_awaddr,
    input  wire [2:0]  s_axil_awprot,
    input  wire        s_axil_awvalid,
    output wire        s_axil_awready,
    input  wire [31:0] s_axil_wdata,
    input  wire [3:0]  s_axil_wstrb,
    input  wire        s_axil_wvalid,
    output wire        s_axil_wready,
    output wire [1:0]  s_axil_bresp,
    output wire        s_axil_bvalid,
    input  wire        s_axil_bready,
    input  wire [31:0] s_axil_araddr,
    input  wire [2:0]  s_axil_arprot,
    input  wire        s_axil_arvalid,
    output wire        s_axil_arready,
    output wire [31:0] s_axil_rdata,
    output wire [1:0]  s_axil_rresp,
    output wire        s_axil_rvalid,
    input  wire        s_axil_rready,

    output wire [3:0]  m_axi_0_awid,
    output wire [31:0] m_axi_0_awaddr,
    output wire [7:0]  m_axi_0_awlen,
    output wire [2:0]  m_axi_0_awsize,
    output wire [1:0]  m_axi_0_awburst,
    output wire        m_axi_0_awlock,
    output wire [3:0]  m_axi_0_awcache,
    output wire [2:0]  m_axi_0_awprot,
    output wire [3:0]  m_axi_0_awqos,
    output wire        m_axi_0_awvalid,
    input  wire        m_axi_0_awready,
    output wire [31:0] m_axi_0_wdata,
    output wire [3:0]  m_axi_0_wstrb,
    output wire        m_axi_0_wlast,
    output wire        m_axi_0_wvalid,
    input  wire        m_axi_0_wready,
    input  wire [3:0]  m_axi_0_bid,
    input  wire [1:0]  m_axi_0_bresp,
    input  wire        m_axi_0_bvalid,
    output wire        m_axi_0_bready,
    output wire [3:0]  m_axi_0_arid,
    output wire [31:0] m_axi_0_araddr,
    output wire [7:0]  m_axi_0_arlen,
    output wire [2:0]  m_axi_0_arsize,
    output wire [1:0]  m_axi_0_arburst,
    output wire        m_axi_0_arlock,
    output wire [3:0]  m_axi_0_arcache,
    output wire [2:0]  m_axi_0_arprot,
    output wire [3:0]  m_axi_0_arqos,
    output wire        m_axi_0_arvalid,
    input  wire        m_axi_0_arready,
    input  wire [3:0]  m_axi_0_rid,
    input  wire [31:0] m_axi_0_rdata,
    input  wire [1:0]  m_axi_0_rresp,
    input  wire        m_axi_0_rlast,
    input  wire        m_axi_0_rvalid,
    output wire        m_axi_0_rready,

    output wire [3:0]  m_axi_1_awid,
    output wire [31:0] m_axi_1_awaddr,
    output wire [7:0]  m_axi_1_awlen,
    output wire [2:0]  m_axi_1_awsize,
    output wire [1:0]  m_axi_1_awburst,
    output wire        m_axi_1_awlock,
    output wire [3:0]  m_axi_1_awcache,
    output wire [2:0]  m_axi_1_awprot,
    output wire [3:0]  m_axi_1_awqos,
    output wire        m_axi_1_awvalid,
    input  wire        m_axi_1_awready,
    output wire [31:0] m_axi_1_wdata,
    output wire [3:0]  m_axi_1_wstrb,
    output wire        m_axi_1_wlast,
    output wire        m_axi_1_wvalid,
    input  wire        m_axi_1_wready,
    input  wire [3:0]  m_axi_1_bid,
    input  wire [1:0]  m_axi_1_bresp,
    input  wire        m_axi_1_bvalid,
    output wire        m_axi_1_bready,
    output wire [3:0]  m_axi_1_arid,
    output wire [31:0] m_axi_1_araddr,
    output wire [7:0]  m_axi_1_arlen,
    output wire [2:0]  m_axi_1_arsize,
    output wire [1:0]  m_axi_1_arburst,
    output wire        m_axi_1_arlock,
    output wire [3:0]  m_axi_1_arcache,
    output wire [2:0]  m_axi_1_arprot,
    output wire [3:0]  m_axi_1_arqos,
    output wire        m_axi_1_arvalid,
    input  wire        m_axi_1_arready,
    input  wire [3:0]  m_axi_1_rid,
    input  wire [31:0] m_axi_1_rdata,
    input  wire [1:0]  m_axi_1_rresp,
    input  wire        m_axi_1_rlast,
    input  wire        m_axi_1_rvalid,
    output wire        m_axi_1_rready,

    output wire [3:0]  m_axi_2_awid,
    output wire [31:0] m_axi_2_awaddr,
    output wire [7:0]  m_axi_2_awlen,
    output wire [2:0]  m_axi_2_awsize,
    output wire [1:0]  m_axi_2_awburst,
    output wire        m_axi_2_awlock,
    output wire [3:0]  m_axi_2_awcache,
    output wire [2:0]  m_axi_2_awprot,
    output wire [3:0]  m_axi_2_awqos,
    output wire        m_axi_2_awvalid,
    input  wire        m_axi_2_awready,
    output wire [31:0] m_axi_2_wdata,
    output wire [3:0]  m_axi_2_wstrb,
    output wire        m_axi_2_wlast,
    output wire        m_axi_2_wvalid,
    input  wire        m_axi_2_wready,
    input  wire [3:0]  m_axi_2_bid,
    input  wire [1:0]  m_axi_2_bresp,
    input  wire        m_axi_2_bvalid,
    output wire        m_axi_2_bready,
    output wire [3:0]  m_axi_2_arid,
    output wire [31:0] m_axi_2_araddr,
    output wire [7:0]  m_axi_2_arlen,
    output wire [2:0]  m_axi_2_arsize,
    output wire [1:0]  m_axi_2_arburst,
    output wire        m_axi_2_arlock,
    output wire [3:0]  m_axi_2_arcache,
    output wire [2:0]  m_axi_2_arprot,
    output wire [3:0]  m_axi_2_arqos,
    output wire        m_axi_2_arvalid,
    input  wire        m_axi_2_arready,
    input  wire [3:0]  m_axi_2_rid,
    input  wire [31:0] m_axi_2_rdata,
    input  wire [1:0]  m_axi_2_rresp,
    input  wire        m_axi_2_rlast,
    input  wire        m_axi_2_rvalid,
    output wire        m_axi_2_rready
);

    wire [2:0]  acc_start;
    wire [2:0]  acc_opcode;
    wire [1:0]  acc_rd;
    wire [1:0]  acc_rs1;
    wire [1:0]  acc_rs2;
    wire [31:0] acc_mem_addr;
    wire [2:0]  acc_done;
    wire [31:0] acc_result0;
    wire [31:0] acc_result1;
    wire [31:0] acc_result2;

    mmio_dispatch u_dispatch (
        .aclk           (aclk),
        .aresetn        (aresetn),

        .s_axil_awaddr  (s_axil_awaddr),
        .s_axil_awprot  (s_axil_awprot),
        .s_axil_awvalid (s_axil_awvalid),
        .s_axil_awready (s_axil_awready),
        .s_axil_wdata   (s_axil_wdata),
        .s_axil_wstrb   (s_axil_wstrb),
        .s_axil_wvalid  (s_axil_wvalid),
        .s_axil_wready  (s_axil_wready),
        .s_axil_bresp   (s_axil_bresp),
        .s_axil_bvalid  (s_axil_bvalid),
        .s_axil_bready  (s_axil_bready),
        .s_axil_araddr  (s_axil_araddr),
        .s_axil_arprot  (s_axil_arprot),
        .s_axil_arvalid (s_axil_arvalid),
        .s_axil_arready (s_axil_arready),
        .s_axil_rdata   (s_axil_rdata),
        .s_axil_rresp   (s_axil_rresp),
        .s_axil_rvalid  (s_axil_rvalid),
        .s_axil_rready  (s_axil_rready),

        .acc_start      (acc_start),
        .acc_opcode     (acc_opcode),
        .acc_rd         (acc_rd),
        .acc_rs1        (acc_rs1),
        .acc_rs2        (acc_rs2),
        .acc_mem_addr   (acc_mem_addr),
        .acc_done       (acc_done),
        .acc_result0    (acc_result0),
        .acc_result1    (acc_result1),
        .acc_result2    (acc_result2)
    );

    vector_accel #(
        .N               (32),
        .SCRATCHPAD_BASE (32'hC000_0000),
        .M_AXI_ID_WIDTH  (4)
    ) u_acc0 (
        .aclk          (aclk),
        .aresetn       (aresetn),
        .start         (acc_start[0]),
        .opcode        (acc_opcode),
        .rd            (acc_rd),
        .rs1           (acc_rs1),
        .rs2           (acc_rs2),
        .mem_addr      (acc_mem_addr),
        .busy          (),
        .done          (acc_done[0]),
        .result_word   (acc_result0),

        .m_axi_awid    (m_axi_0_awid),
        .m_axi_awaddr  (m_axi_0_awaddr),
        .m_axi_awlen   (m_axi_0_awlen),
        .m_axi_awsize  (m_axi_0_awsize),
        .m_axi_awburst (m_axi_0_awburst),
        .m_axi_awlock  (m_axi_0_awlock),
        .m_axi_awcache (m_axi_0_awcache),
        .m_axi_awprot  (m_axi_0_awprot),
        .m_axi_awqos   (m_axi_0_awqos),
        .m_axi_awvalid (m_axi_0_awvalid),
        .m_axi_awready (m_axi_0_awready),
        .m_axi_wdata   (m_axi_0_wdata),
        .m_axi_wstrb   (m_axi_0_wstrb),
        .m_axi_wlast   (m_axi_0_wlast),
        .m_axi_wvalid  (m_axi_0_wvalid),
        .m_axi_wready  (m_axi_0_wready),
        .m_axi_bid     (m_axi_0_bid),
        .m_axi_bresp   (m_axi_0_bresp),
        .m_axi_bvalid  (m_axi_0_bvalid),
        .m_axi_bready  (m_axi_0_bready),
        .m_axi_arid    (m_axi_0_arid),
        .m_axi_araddr  (m_axi_0_araddr),
        .m_axi_arlen   (m_axi_0_arlen),
        .m_axi_arsize  (m_axi_0_arsize),
        .m_axi_arburst (m_axi_0_arburst),
        .m_axi_arlock  (m_axi_0_arlock),
        .m_axi_arcache (m_axi_0_arcache),
        .m_axi_arprot  (m_axi_0_arprot),
        .m_axi_arqos   (m_axi_0_arqos),
        .m_axi_arvalid (m_axi_0_arvalid),
        .m_axi_arready (m_axi_0_arready),
        .m_axi_rid     (m_axi_0_rid),
        .m_axi_rdata   (m_axi_0_rdata),
        .m_axi_rresp   (m_axi_0_rresp),
        .m_axi_rlast   (m_axi_0_rlast),
        .m_axi_rvalid  (m_axi_0_rvalid),
        .m_axi_rready  (m_axi_0_rready)
    );

    assign acc_done[1]     = 1'b1;
    assign acc_done[2]     = 1'b1;
    assign acc_result1     = 32'd0;
    assign acc_result2     = 32'd0;

    assign m_axi_1_awid    = 4'd0;
    assign m_axi_1_awaddr  = 32'd0;
    assign m_axi_1_awlen   = 8'd0;
    assign m_axi_1_awsize  = 3'd0;
    assign m_axi_1_awburst = 2'd0;
    assign m_axi_1_awlock  = 1'b0;
    assign m_axi_1_awcache = 4'd0;
    assign m_axi_1_awprot  = 3'd0;
    assign m_axi_1_awqos   = 4'd0;
    assign m_axi_1_awvalid = 1'b0;
    assign m_axi_1_wdata   = 32'd0;
    assign m_axi_1_wstrb   = 4'd0;
    assign m_axi_1_wlast   = 1'b0;
    assign m_axi_1_wvalid  = 1'b0;
    assign m_axi_1_bready  = 1'b0;
    assign m_axi_1_arid    = 4'd0;
    assign m_axi_1_araddr  = 32'd0;
    assign m_axi_1_arlen   = 8'd0;
    assign m_axi_1_arsize  = 3'd0;
    assign m_axi_1_arburst = 2'd0;
    assign m_axi_1_arlock  = 1'b0;
    assign m_axi_1_arcache = 4'd0;
    assign m_axi_1_arprot  = 3'd0;
    assign m_axi_1_arqos   = 4'd0;
    assign m_axi_1_arvalid = 1'b0;
    assign m_axi_1_rready  = 1'b0;

    assign m_axi_2_awid    = 4'd0;
    assign m_axi_2_awaddr  = 32'd0;
    assign m_axi_2_awlen   = 8'd0;
    assign m_axi_2_awsize  = 3'd0;
    assign m_axi_2_awburst = 2'd0;
    assign m_axi_2_awlock  = 1'b0;
    assign m_axi_2_awcache = 4'd0;
    assign m_axi_2_awprot  = 3'd0;
    assign m_axi_2_awqos   = 4'd0;
    assign m_axi_2_awvalid = 1'b0;
    assign m_axi_2_wdata   = 32'd0;
    assign m_axi_2_wstrb   = 4'd0;
    assign m_axi_2_wlast   = 1'b0;
    assign m_axi_2_wvalid  = 1'b0;
    assign m_axi_2_bready  = 1'b0;
    assign m_axi_2_arid    = 4'd0;
    assign m_axi_2_araddr  = 32'd0;
    assign m_axi_2_arlen   = 8'd0;
    assign m_axi_2_arsize  = 3'd0;
    assign m_axi_2_arburst = 2'd0;
    assign m_axi_2_arlock  = 1'b0;
    assign m_axi_2_arcache = 4'd0;
    assign m_axi_2_arprot  = 3'd0;
    assign m_axi_2_arqos   = 4'd0;
    assign m_axi_2_arvalid = 1'b0;
    assign m_axi_2_rready  = 1'b0;

endmodule
