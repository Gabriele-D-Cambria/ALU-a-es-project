onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /alu_tb/clk
add wave -noupdate /alu_tb/reset
add wave -noupdate -radix binary /alu_tb/op_code_ext
add wave -noupdate /alu_tb/indata_ext
add wave -noupdate /alu_tb/in_valid_ext
add wave -noupdate /alu_tb/outdata_ext
add wave -noupdate /alu_tb/zflag_ext
add wave -noupdate /alu_tb/out_valid_ext
add wave -noupdate /alu_tb/testing
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {297 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {311 ns}
