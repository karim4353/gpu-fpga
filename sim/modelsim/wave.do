# wave.do
# Waveform configuration for debugging in ModelSim

# Add signals for tb_alu
add wave -group ALU -position end sim:/tb_alu/clk
add wave -group ALU -position end sim:/tb_alu/rst
add wave -group ALU -position end sim:/tb_alu/enable
add wave -group ALU -position end sim:/tb_alu/vec_opcode
add wave -group ALU -position end sim:/tb_alu/scalar_opcode
add wave -group ALU -position end sim:/tb_alu/vec_data_a
add wave -group ALU -position end sim:/tb_alu/vec_data_b
add wave -group ALU -position end sim:/tb_alu/vec_result
add wave -group ALU -position end sim:/tb_alu/scalar_data_a
add wave -group ALU -position end sim:/tb_alu/scalar_data_b
add wave -group ALU -position end sim:/tb_alu/scalar_result
add wave -group ALU -position end sim:/tb_alu/vec_valid
add wave -group ALU -position end sim:/tb_alu/scalar_valid

# Add signals for tb_control
add wave -group Control -position end sim:/tb_control/clk
add wave -group Control -position end sim:/tb_control/rst
add wave -group Control -position end sim:/tb_control/instr_opcode
add wave -group Control -position end sim:/tb_control/pipeline_stall
add wave -group Control -position end sim:/tb_control/control_signals
add wave -group Control -position end sim:/tb_control/pipeline_enable

# Add signals for tb_fetch_decode
add wave -group FetchDecode -position end sim:/tb_fetch_decode/clk
add wave -group FetchDecode -position end sim:/tb_fetch_decode/rst
add wave -group FetchDecode -position end sim:/tb_fetch_decode/fetch_enable
add wave -group FetchDecode -position end sim:/tb_fetch_decode/decode_enable
add wave -group FetchDecode -position end sim:/tb_fetch_decode/pc_in
add wave -group FetchDecode -position end sim:/tb_fetch_decode/pc_out
add wave -group FetchDecode -position end sim:/tb_fetch_decode/instr_out
add wave -group FetchDecode -position end sim:/tb_fetch_decode/opcode_out
add wave -group FetchDecode -position end sim:/tb_fetch_decode/dest_reg
add wave -group FetchDecode -position end sim:/tb_fetch_decode/src1_reg
add wave -group FetchDecode -position end sim:/tb_fetch_decode/src2_reg

# Add signals for tb_issue
add wave -group Issue -position end sim:/tb_issue/clk
add wave -group Issue -position end sim:/tb_issue/rst
add wave -group Issue -position end sim:/tb_issue/enable
add wave -group Issue -position end sim:/tb_issue/opcode_in
add wave -group Issue -position end sim:/tb_issue/issue_opcode
add wave -group Issue -position end sim:/tb_issue/dest_reg_in
add wave -group Issue -position end sim:/tb_issue/issue_dest_reg
add wave -group Issue -position end sim:/tb_issue/issue_valid

# Add signals for tb_execute
add wave -group Execute -position end sim:/tb_execute/clk
add wave -group Execute -position end sim:/tb_execute/rst
add wave -group Execute -position end sim:/tb_execute/enable
add wave -group Execute -position end sim:/tb_execute/opcode_in
add wave -group Execute -position end sim:/tb_execute/src1_data
add wave -group Execute -position end sim:/tb_execute/src2_data
add wave -group Execute -position end sim:/tb_execute/result_out
add wave -group Execute -position end sim:/tb_execute/mem_addr
add wave -group Execute -position end sim:/tb_execute/mem_data_out
add wave -group Execute -position end sim:/tb_execute/mem_write_en

# Add signals for tb_writeback
add wave -group Writeback -position end sim:/tb_writeback/clk
add wave -group Writeback -position end sim:/tb_writeback/rst
add wave -group Writeback -position end sim:/tb_writeback/enable
add wave -group Writeback -position end sim:/tb_writeback/opcode_in
add wave -group Writeback -position end sim:/tb_writeback/result_in
add wave -group Writeback -position end sim:/tb_writeback/reg_write_data
add wave -group Writeback -position end sim:/tb_writeback/reg_write_en

# Add signals for tb_memory
add wave -group Memory -position end sim:/tb_memory/clk
add wave -group Memory -position end sim:/tb_memory/rst
add wave -group Memory -position end sim:/tb_memory/reg_write_en
add wave -group Memory -position end sim:/tb_memory/reg_write_addr
add wave -group Memory -position end sim:/tb_memory/reg_write_data
add wave -group Memory -position end sim:/tb_memory/reg_read_data1
add wave -group Memory -position end sim:/tb_memory/cache_addr
add wave -group Memory -position end sim:/tb_memory/cache_write_data
add wave -group Memory -position end sim:/tb_memory/cache_read_data
add wave -group Memory -position end sim:/tb_memory/cache_hit
add wave -group Memory -position end sim:/tb_memory/sram_addr
add wave -group Memory -position end sim:/tb_memory/sram_data

# Add signals for tb_interconnect
add wave -group Interconnect -position end sim:/tb_interconnect/clk
add wave -group Interconnect -position end sim:/tb_interconnect/rst
add wave -group Interconnect -position end sim:/tb_interconnect/req_in
add wave -group Interconnect -position end sim:/tb_interconnect/resp_out
add wave -group Interconnect -position end sim:/tb_interconnect/mem_addr
add wave -group Interconnect -position end sim:/tb_interconnect/mem_data_out
add wave -group Interconnect -position end sim:/tb_interconnect/mem_write_en

# Add signals for tb_io
add wave -group IO -position end sim:/tb_io/clk
add wave -group IO -position end sim:/tb_io/rst
add wave -group IO -position end sim:/tb_io/s_axi_awaddr
add wave -group IO -position end sim:/tb_io/s_axi_wdata
add wave -group IO -position end sim:/tb_io/s_axi_bresp
add wave -group IO -position end sim:/tb_io/s_axi_araddr
add wave -group IO -position end sim:/tb_io/s_axi_rdata
add wave -group IO -position end sim:/tb_io/uart_tx
add wave -group IO -position end sim:/tb_io/uart_rx

# Add signals for tb_core
add wave -group Core -position end sim:/tb_core/clk
add wave -group Core -position end sim:/tb_core/rst
add wave -group Core -position end sim:/tb_core/instr_mem_addr
add wave -group Core -position end sim:/tb_core/instr_mem_data
add wave -group Core -position end sim:/tb_core/data_mem_addr
add wave -group Core -position end sim:/tb_core/data_mem_data_out
add wave -group Core -position end sim:/tb_core/core_valid

# Add signals for tb_gpu_top
add wave -group GPUTop -position end sim:/tb_gpu_top/clk
add wave -group GPUTop -position end sim:/tb_gpu_top/rst
add wave -group GPUTop -position end sim:/tb_gpu_top/s_axi_awaddr
add wave -group GPUTop -position end sim:/tb_gpu_top/s_axi_wdata
add wave -group GPUTop -position end sim:/tb_gpu_top/s_axi_bresp
add wave -group GPUTop -position end sim:/tb_gpu_top/s_axi_araddr
add wave -group GPUTop -position end sim:/tb_gpu_top/s_axi_rdata
add wave -group GPUTop -position end sim:/tb_gpu_top/uart_tx

# Configure waveform display
configure wave -timelineunits ns
configure wave -signalnamewidth 1