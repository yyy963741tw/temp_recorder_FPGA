#-- Lattice Semiconductor Corporation Ltd.
#-- Synplify OEM project file

#device options
set_option -technology MACHXO2
set_option -part LCMXO2_4000HC
set_option -package TG144C
set_option -speed_grade -4

#compilation/mapping options
set_option -symbolic_fsm_compiler true
set_option -resource_sharing true

#use verilog 2001 standard option
set_option -vlog_std v2001

#map options
set_option -frequency 100
set_option -maxfan 1000
set_option -auto_constrain_io 0
set_option -disable_io_insertion false
set_option -retiming false; set_option -pipe true
set_option -force_gsr false
set_option -compiler_compatible 0
set_option -dup false

set_option -default_enum_encoding default

#simulation options


#timing analysis options



#automatic place and route (vendor) options
set_option -write_apr_constraint 1

#synplifyPro options
set_option -fix_gated_and_generated_clocks 1
set_option -update_models_cp 0
set_option -resolve_multiple_driver 0


set_option -seqshift_no_replicate 0

#-- add_file options
set_option -include_path {F:/wu/LATTICE/IICxN}
add_file -vhdl -lib "work" {F:/wu/LATTICE/IICxN/CY22150/i2c_master.vhd}
add_file -verilog -vlog_std v2001 {F:/wu/LATTICE/IICxN/Top.v}
add_file -verilog -vlog_std v2001 {F:/wu/LATTICE/IICxN/impl1/source/spi.v}
add_file -verilog -vlog_std v2001 {F:/wu/LATTICE/IICxN/impl1/source/SPI_Data_Get.v}
add_file -verilog -vlog_std v2001 {F:/wu/LATTICE/IICxN/i2c_top.v}
add_file -verilog -vlog_std v2001 {F:/wu/LATTICE/IICxN/One_Shot_Rst_V2.v}

#-- top module name
set_option -top_module Top_V

#-- set result format/file last
project -result_file {F:/wu/LATTICE/IICxN/impl1/IICxN_impl1.edi}

#-- error message log file
project -log_file {IICxN_impl1.srf}

#-- set any command lines input by customer


#-- run Synplify with 'arrange HDL file'
project -run hdl_info_gen -fileorder
project -run
