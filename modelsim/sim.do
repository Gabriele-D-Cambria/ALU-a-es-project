# Clean and Recreate Work Library
if {[file exists work]} {
  vdel -lib work -all
}

vlib work
vmap work work

# Compile in order
vcom -work work ../src/REG.vhdl
vcom -work work ../src/ALU.vhdl
vcom -work work ../tb/ALU_tb.vhdl

# Start Simulation
vsim -voptargs="+acc" work.ALU_tb

# Load waveform only in GUI
if {[batch_mode]} {
  if {[file exists wave.do]} {
      do wave.do
  } else {
      add wave -position insertpoint sim:/alu_tb/*
  }
}

# Run all
run -all

if {![batch_mode]} {
  wave zoom full
}
