# OpenSource HW -- Vector Accelerator for Checkpointing ISP

FP32 SIMD vector engine with specialized reducution logic.
Connected via AXI Lite interface, connectable via PCIe.

Contains constraints for use on AMD (Xilinx) VCU118 PCIe IP (XDMA).

## Files

- `rtl/vector_accel.sv`: N-PE SIMD vector accelerator with a 4 KB scratchpad and one AXI4 master.
- `rtl/pe.sv`: Processing element: four 32-bit registers plus one pipelined FP32 adder.
- `rtl/mmio_dispatch.sv`: AXI-Lite slave routing host commands to accelerators; a read triggers execution.
- `rtl/mmio_dispatch_wrap.v`: Verilog wrapper instantiating the dispatcher and vector accelerators for the block design.
- `rtl/scratchpad_4kb.sv`: 4 KB simple-dual-port BRAM scratchpad (1024 x 32-bit words).
- `rtl/fp32_add.sv`: Pipelined IEEE-754 FP32 adder, four-cycle latency.
- `rtl/fp32_addmax.sv`: Shared FP32 node computing sum or max; reduction-tree building block.
- `rtl/fp32_gt.sv`: Combinational FP32 strict greater-than comparator.
- `rtl/fp32_reduce_tree.sv`: Binary reduction tree of fp32_addmax nodes for sum/max over N inputs.
- `constraints/top.xdc`: VCU118 pin, clock, timing, and bitstream constraints.
- `scripts/format_rtl.sh`: Format all rtl/ Verilog files with verible-verilog-format.

## License

This project is licensed under the GNU General Public License v2.0 only (GPL-2.0-only). See the LICENSE file for details.

## Acknowledgement

This work was supported by Samsung Research Funding & Incubation Center for Future Technology of Samsung Electronics under Project Number SRFC-IT2302-05.
