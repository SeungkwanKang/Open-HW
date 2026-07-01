set_property PACKAGE_PIN AL8 [get_ports {pcie_refclk_clk_n[0]}]
set_property PACKAGE_PIN AL9 [get_ports {pcie_refclk_clk_p[0]}]
create_clock -period 10.000 -name pcie_refclk [get_ports {pcie_refclk_clk_p[0]}]
