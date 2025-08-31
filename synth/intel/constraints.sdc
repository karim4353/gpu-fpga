# constraints.sdc
# Timing constraints for Intel/Altera FPGA synthesis in Quartus
# Target: Cyclone V (e.g., 5CEFA7F31C6)

# Clock constraint for main clock (100 MHz)
create_clock -name clk -period 10.000 [get_ports {clk}]

# Reset pin
set_input_pin -pin_name {rst} -iostandard "3.3-V LVTTL" -location PIN_AH12

# UART pins
set_output_pin -pin_name {uart_tx} -iostandard "3.3-V LVTTL" -location PIN_AJ14
set_input_pin -pin_name {uart_rx} -iostandard "3.3-V LVTTL" -location PIN_AK14

# AXI4-Lite interface pins (example assignments for Cyclone V)
set_input_pin -pin_name {s_axi_awaddr[0]} -iostandard "3.3-V LVTTL" -location PIN_AE15
set_input_pin -pin_name {s_axi_awaddr[1]} -iostandard "3.3-V LVTTL" -location PIN_AF15
set_input_pin -pin_name {s_axi_awaddr[2]} -iostandard "3.3-V LVTTL" -location PIN_AG15
set_input_pin -pin_name {s_axi_awaddr[3]} -iostandard "3.3-V LVTTL" -location PIN_AH15
set_input_pin -pin_name {s_axi_awaddr[4]} -iostandard "3.3-V LVTTL" -location PIN_AJ15
set_input_pin -pin_name {s_axi_awaddr[5]} -iostandard "3.3-V LVTTL" -location PIN_AK15
set_input_pin -pin_name {s_axi_awaddr[6]} -iostandard "3.3-V LVTTL" -location PIN_AL15
set_input_pin -pin_name {s_axi_awaddr[7]} -iostandard "3.3-V LVTTL" -location PIN_AM15
set_input_pin -pin_name {s_axi_awaddr[8]} -iostandard "3.3-V LVTTL" -location PIN_AN15
set_input_pin -pin_name {s_axi_awaddr[9]} -iostandard "3.3-V LVTTL" -location PIN_AP15
set_input_pin -pin_name {s_axi_awaddr[10]} -iostandard "3.3-V LVTTL" -location PIN_AR15
set_input_pin -pin_name {s_axi_awaddr[11]} -iostandard "3.3-V LVTTL" -location PIN_AT15
set_input_pin -pin_name {s_axi_awaddr[12]} -iostandard "3.3-V LVTTL" -location PIN_AU15
set_input_pin -pin_name {s_axi_awaddr[13]} -iostandard "3.3-V LVTTL" -location PIN_AV15
set_input_pin -pin_name {s_axi_awaddr[14]} -iostandard "3.3-V LVTTL" -location PIN_AW15
set_input_pin -pin_name {s_axi_awaddr[15]} -iostandard "3.3-V LVTTL" -location PIN_AY15
set_input_pin -pin_name {s_axi_awaddr[16]} -iostandard "3.3-V LVTTL" -location PIN_BA15
set_input_pin -pin_name {s_axi_awaddr[17]} -iostandard "3.3-V LVTTL" -location PIN_BB15
set_input_pin -pin_name {s_axi_awaddr[18]} -iostandard "3.3-V LVTTL" -location PIN_BC15
set_input_pin -pin_name {s_axi_awaddr[19]} -iostandard "3.3-V LVTTL" -location PIN_BD15
set_input_pin -pin_name {s_axi_awaddr[20]} -iostandard "3.3-V LVTTL" -location PIN_BE15
set_input_pin -pin_name {s_axi_awaddr[21]} -iostandard "3.3-V LVTTL" -location PIN_BF15
set_input_pin -pin_name {s_axi_awaddr[22]} -iostandard "3.3-V LVTTL" -location PIN_BG15
set_input_pin -pin_name {s_axi_awaddr[23]} -iostandard "3.3-V LVTTL" -location PIN_BH15
set_input_pin -pin_name {s_axi_awaddr[24]} -iostandard "3.3-V LVTTL" -location PIN_BJ15
set_input_pin -pin_name {s_axi_awaddr[25]} -iostandard "3.3-V LVTTL" -location PIN_BK15
set_input_pin -pin_name {s_axi_awaddr[26]} -iostandard "3.3-V LVTTL" -location PIN_BL15
set_input_pin -pin_name {s_axi_awaddr[27]} -iostandard "3.3-V LVTTL" -location PIN_BM15
set_input_pin -pin_name {s_axi_awaddr[28]} -iostandard "3.3-V LVTTL" -location PIN_BN15
set_input_pin -pin_name {s_axi_awaddr[29]} -iostandard "3.3-V LVTTL" -location PIN_BP15
set_input_pin -pin_name {s_axi_awaddr[30]} -iostandard "3.3-V LVTTL" -location PIN_BR15
set_input_pin -pin_name {s_axi_awaddr[31]} -iostandard "3.3-V LVTTL" -location PIN_BT15
set_input_pin -pin_name {s_axi_awvalid} -iostandard "3.3-V LVTTL" -location PIN_BU15
set_output_pin -pin_name {s_axi_awready} -iostandard "3.3-V LVTTL" -location PIN_BV15
set_input_pin -pin_name {s_axi_wdata[0]} -iostandard "3.3-V LVTTL" -location PIN_BW15
set_input_pin -pin_name {s_axi_wdata[1]} -iostandard "3.3-V LVTTL" -location PIN_BY15
set_input_pin -pin_name {s_axi_wdata[2]} -iostandard "3.3-V LVTTL" -location PIN_CA15
set_input_pin -pin_name {s_axi_wdata[3]} -iostandard "3.3-V LVTTL" -location PIN_CB15
set_input_pin -pin_name {s_axi_wdata[4]} -iostandard "3.3-V LVTTL" -location PIN_CC15
set_input_pin -pin_name {s_axi_wdata[5]} -iostandard "3.3-V LVTTL" -location PIN_CD15
set_input_pin -pin_name {s_axi_wdata[6]} -iostandard "3.3-V LVTTL" -location PIN_CE15
set_input_pin -pin_name {s_axi_wdata[7]} -iostandard "3.3-V LVTTL" -location PIN_CF15
set_input_pin -pin_name {s_axi_wdata[8]} -iostandard "3.3-V LVTTL" -location PIN_CG15
set_input_pin -pin_name {s_axi_wdata[9]} -iostandard "3.3-V LVTTL" -location PIN_CH15
set_input_pin -pin_name {s_axi_wdata[10]} -iostandard "3.3-V LVTTL" -location PIN_CJ15
set_input_pin -pin_name {s_axi_wdata[11]} -iostandard "3.3-V LVTTL" -location PIN_CK15
set_input_pin -pin_name {s_axi_wdata[12]} -iostandard "3.3-V LVTTL" -location PIN_CL15
set_input_pin -pin_name {s_axi_wdata[13]} -iostandard "3.3-V LVTTL" -location PIN_CM15
set_input_pin -pin_name {s_axi_wdata[14]} -iostandard "3.3-V LVTTL" -location PIN_CN15
set_input_pin -pin_name {s_axi_wdata[15]} -iostandard "3.3-V LVTTL" -location PIN_CP15
set_input_pin -pin_name {s_axi_wdata[16]} -iostandard "3.3-V LVTTL" -location PIN_CR15
set_input_pin -pin_name {s_axi_wdata[17]} -iostandard "3.3-V LVTTL" -location PIN_CT15
set_input_pin -pin_name {s_axi_wdata[18]} -iostandard "3.3-V LVTTL" -location PIN_CU15
set_input_pin -pin_name {s_axi_wdata[19]} -iostandard "3.3-V LVTTL" -location PIN_CV15
set_input_pin -pin_name {s_axi_wdata[20]} -iostandard "3.3-V LVTTL" -location PIN_CW15
set_input_pin -pin_name {s_axi_wdata[21]} -iostandard "3.3-V LVTTL" -location PIN_CY15
set_input_pin -pin_name {s_axi_wdata[22]} -iostandard "3.3-V LVTTL" -location PIN_DA15
set_input_pin -pin_name {s_axi_wdata[23]} -iostandard "3.3-V LVTTL" -location PIN_DB15
set_input_pin -pin_name {s_axi_wdata[24]} -iostandard "3.3-V LVTTL" -location PIN_DC15
set_input_pin -pin_name {s_axi_wdata[25]} -iostandard "3.3-V LVTTL" -location PIN_DD15
set_input_pin -pin_name {s_axi_wdata[26]} -iostandard "3.3-V LVTTL" -location PIN_DE15
set_input_pin -pin_name {s_axi_wdata[27]} -iostandard "3.3-V LVTTL" -location PIN_DF15
set_input_pin -pin_name {s_axi_wdata[28]} -iostandard "3.3-V LVTTL" -location PIN_DG15
set_input_pin -pin_name {s_axi_wdata[29]} -iostandard "3.3-V LVTTL" -location PIN_DH15
set_input_pin -pin_name {s_axi_wdata[30]} -iostandard "3.3-V LVTTL" -location PIN_DJ15
set_input_pin -pin_name {s_axi_wdata[31]} -iostandard "3.3-V LVTTL" -location PIN_DK15
set_input_pin -pin_name {s_axi_wvalid} -iostandard "3.3-V LVTTL" -location PIN_DL15
set_output_pin -pin_name {s_axi_wready} -iostandard "3.3-V LVTTL" -location PIN_DM15
set_output_pin -pin_name {s_axi_bresp[0]} -iostandard "3.3-V LVTTL" -location PIN_DN15
set_output_pin -pin_name {s_axi_bresp[1]} -iostandard "3.3-V LVTTL" -location PIN_DP15
set_output_pin -pin_name {s_axi_bvalid} -iostandard "3.3-V LVTTL" -location PIN_DR15
set_input_pin -pin_name {s_axi_bready} -iostandard "3.3-V LVTTL" -location PIN_DT15
set_input_pin -pin_name {s_axi_araddr[0]} -iostandard "3.3-V LVTTL" -location PIN_DU15
set_input_pin -pin_name {s_axi_araddr[1]} -iostandard "3.3-V LVTTL" -location PIN_DV15
set_input_pin -pin_name {s_axi_araddr[2]} -iostandard "3.3-V LVTTL" -location PIN_DW15
set_input_pin -pin_name {s_axi_araddr[3]} -iostandard "3.3-V LVTTL" -location PIN_DY15
set_input_pin -pin_name {s_axi_araddr[4]} -iostandard "3.3-V LVTTL" -location PIN_EA15
set_input_pin -pin_name {s_axi_araddr[5]} -iostandard "3.3-V LVTTL" -location PIN_EB15
set_input_pin -pin_name {s_axi_araddr[6]} -iostandard "3.3-V LVTTL" -location PIN_EC15
set_input_pin -pin_name {s_axi_araddr[7]} -iostandard "3.3-V LVTTL" -location PIN_ED15
set_input_pin -pin_name {s_axi_araddr[8]} -iostandard "3.3-V LVTTL" -location PIN_EE15
set_input_pin -pin_name {s_axi_araddr[9]} -iostandard "3.3-V LVTTL" -location PIN_EF15
set_input_pin -pin_name {s_axi_araddr[10]} -iostandard "3.3-V LVTTL" -location PIN_EG15
set_input_pin -pin_name {s_axi_araddr[11]} -iostandard "3.3-V LVTTL" -location PIN_EH15
set_input_pin -pin_name {s_axi_araddr[12]} -iostandard "3.3-V LVTTL" -location PIN_EJ15
set_input_pin -pin_name {s_axi_araddr[13]} -iostandard "3.3-V LVTTL" -location PIN_EK15
set_input_pin -pin_name {s_axi_araddr[14]} -iostandard "3.3-V LVTTL" -location PIN_EL15
set_input_pin -pin_name {s_axi_araddr[15]} -iostandard "3.3-V LVTTL" -location PIN_EM15
set_input_pin -pin_name {s_axi_araddr[16]} -iostandard "3.3-V LVTTL" -location PIN_EN15
set_input_pin -pin_name {s_axi_araddr[17]} -iostandard "3.3-V LVTTL" -location PIN_EP15
set_input_pin -pin_name {s_axi_araddr[18]} -iostandard "3.3-V LVTTL" -location PIN_ER15
set_input_pin -pin_name {s_axi_araddr[19]} -iostandard "3.3-V LVTTL" -location PIN_ET15
set_input_pin -pin_name {s_axi_araddr[20]} -iostandard "3.3-V LVTTL" -location PIN_EU15
set_input_pin -pin_name {s_axi_araddr[21]} -iostandard "3.3-V LVTTL" -location PIN_EV15
set_input_pin -pin_name {s_axi_araddr[22]} -iostandard "3.3-V LVTTL" -location PIN_EW15
set_input_pin -pin_name {s_axi_araddr[23]} -iostandard "3.3-V LVTTL" -location PIN_EY15
set_input_pin -pin_name {s_axi_araddr[24]} -iostandard "3.3-V LVTTL" -location PIN_FA15
set_input_pin -pin_name {s_axi_araddr[25]} -iostandard "3.3-V LVTTL" -location PIN_FB15
set_input_pin -pin_name {s_axi_araddr[26]} -iostandard "3.3-V LVTTL" -location PIN_FC15
set_input_pin -pin_name {s_axi_araddr[27]} -iostandard "3.3-V LVTTL" -location PIN_FD15
set_input_pin -pin_name {s_axi_araddr[28]} -iostandard "3.3-V LVTTL" -location PIN_FE15
set_input_pin -pin_name {s_axi_araddr[29]} -iostandard "3.3-V LVTTL" -location PIN_FF15
set_input_pin -pin_name {s_axi_araddr[30]} -iostandard "3.3-V LVTTL" -location PIN_FG15
set_input_pin -pin_name {s_axi_araddr[31]} -iostandard "3.3-V LVTTL" -location PIN_FH15
set_input_pin -pin_name {s_axi_arvalid} -iostandard "3.3-V LVTTL" -location PIN_FJ15
set_output_pin -pin_name {s_axi_arready} -iostandard "3.3-V LVTTL" -location PIN_FK15
set_output_pin -pin_name {s_axi_rdata[0]} -iostandard "3.3-V LVTTL" -location PIN_FL15
set_output_pin -pin_name {s_axi_rdata[1]} -iostandard "3.3-V LVTTL" -location PIN_FM15
set_output_pin -pin_name {s_axi_rdata[2]} -iostandard "3.3-V LVTTL" -location PIN_FN15
set_output_pin -pin_name {s_axi_rdata[3]} -iostandard "3.3-V LVTTL" -location PIN_FP15
set_output_pin -pin_name {s_axi_rdata[4]} -iostandard "3.3-V LVTTL" -location PIN_FR15
set_output_pin -pin_name {s_axi_rdata[5]} -iostandard "3.3-V LVTTL" -location PIN_FT15
set_output_pin -pin_name {s_axi_rdata[6]} -iostandard "3.3-V LVTTL" -location PIN_FU15
set_output_pin -pin_name {s_axi_rdata[7]} -iostandard "3.3-V LVTTL" -location PIN_FV15
set_output_pin -pin_name {s_axi_rdata[8]} -iostandard "3.3-V LVTTL" -location PIN_FW15
set_output_pin -pin_name {s_axi_rdata[9]} -iostandard "3.3-V LVTTL" -location PIN_FY15
set_output_pin -pin_name {s_axi_rdata[10]} -iostandard "3.3-V LVTTL" -location PIN_GA15
set_output_pin -pin_name {s_axi_rdata[11]} -iostandard "3.3-V LVTTL" -location PIN_GB15
set_output_pin -pin_name {s_axi_rdata[12]} -iostandard "3.3-V LVTTL" -location PIN_GC15
set_output_pin -pin_name {s_axi_rdata[13]} -iostandard "3.3-V LVTTL" -location PIN_GD15
set_output_pin -pin_name {s_axi_rdata[14]} -iostandard "3.3-V LVTTL" -location PIN_GE15
set_output_pin -pin_name {s_axi_rdata[15]} -iostandard "3.3-V LVTTL" -location PIN_GF15
set_output_pin -pin_name {s_axi_rdata[16]} -iostandard "3.3-V LVTTL" -location PIN_GG15
set_output_pin -pin_name {s_axi_rdata[17]} -iostandard "3.3-V LVTTL" -location PIN_GH15
set_output_pin -pin_name {s_axi_rdata[18]} -iostandard "3.3-V LVTTL" -location PIN_GJ15
set_output_pin -pin_name {s_axi_rdata[19]} -iostandard "3.3-V LVTTL" -location PIN_GK15
set_output_pin -pin_name {s_axi_rdata[20]} -iostandard "3.3-V LVTTL" -location PIN_GL15
set_output_pin -pin_name {s_axi_rdata[21]} -iostandard "3.3-V LVTTL" -location PIN_GM15
set_output_pin -pin_name {s_axi_rdata[22]} -iostandard "3.3-V LVTTL" -location PIN_GN15
set_output_pin -pin_name {s_axi_rdata[23]} -iostandard "3.3-V LVTTL" -location PIN_GP15
set_output_pin -pin_name {s_axi_rdata[24]} -iostandard "3.3-V LVTTL" -location PIN_GR15
set_output_pin -pin_name {s_axi_rdata[25]} -iostandard "3.3-V LVTTL" -location PIN_GT15
set_output_pin -pin_name {s_axi_rdata[26]} -iostandard "3.3-V LVTTL" -location PIN_GU15
set_output_pin -pin_name {s_axi_rdata[27]} -iostandard "3.3-V LVTTL" -location PIN_GV15
set_output_pin -pin_name {s_axi_rdata[28]} -iostandard "3.3-V LVTTL" -location PIN_GW15
set_output_pin -pin_name {s_axi_rdata[29]} -iostandard "3.3-V LVTTL" -location PIN_GY15
set_output_pin -pin_name {s_axi_rdata[30]} -iostandard "3.3-V LVTTL" -location PIN_HA15
set_output_pin -pin_name {s_axi_rdata[31]} -iostandard "3.3-V LVTTL" -location PIN_HB15
set_output_pin -pin_name {s_axi_rresp[0]} -iostandard "3.3-V LVTTL" -location PIN_HC15
set_output_pin -pin_name {s_axi_rresp[1]} -iostandard "3.3-V LVTTL" -location PIN_HD15
set_output_pin -pin_name {s_axi_rvalid} -iostandard "3.3-V LVTTL" -location PIN_HE15
set_input_pin -pin_name {s_axi_rready} -iostandard "3.3-V LVTTL" -location PIN_HF15

# Timing constraints
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {rst}]
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {uart_rx}]
set_output_delay -clock [get_clocks clk] 2.0 [get_ports {uart_tx}]
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_awaddr[*]}]
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_awvalid}]
set_output_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_awready}]
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_wdata[*]}]
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_wvalid}]
set_output_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_wready}]
set_output_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_bresp[*]}]
set_output_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_bvalid}]
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_bready}]
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_araddr[*]}]
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_arvalid}]
set_output_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_arready}]
set_output_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_rdata[*]}]
set_output_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_rresp[*]}]
set_output_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_rvalid}]
set_input_delay -clock [get_clocks clk] 2.0 [get_ports {s_axi_rready}]

# False paths for asynchronous reset
set_false_path -from [get_ports {rst}]