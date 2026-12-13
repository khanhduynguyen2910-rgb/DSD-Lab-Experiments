# Timing constraint for the DE2-115 50 MHz board clock
create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
derive_clock_uncertainty
