# Measurements for P76151026 (T1-T5)

- T1 Q1: UART_DIVIDER=25 -> cycles=instret=74061; UART_DIVIDER=50 -> 125049.
- T1 Q2: RAM_BYTES=1048576 -> halt cause=5 (exit 69) at pc=0x80000194; 1M link.ld -> 31237.
- T1 Q3: LOOPS=1600 -> 782483, LOOPS=1400 -> 684683 (489 cycles/loop, 83 overhead).
- T2 Q1: DIV_LATENCY=34 -> 2337510/2064796, DIV_LATENCY=66 -> 2594182/2064796 (N_norm=8021, N_spec=0).
- T3 Q2: TICK_DIVISOR=58 -> irqtrap 0 of 8 in checksum, cycles=699919 instret=525032; perf unchanged.
- T4 Q1: I_WAIT=3 D_WAIT=2 Forward -> Dhrystone CPI=2.741, hpm6=131527 (+1000 over 3*hpm2 -> needs fetchDepth=5), hpm7=193006.
- T5 Q1: Forward duremark -> hpm_cycles=1736616 (+472168 = +142033 hpm6 + 330135 hpm7).
- T5 Q2: RAM_WAIT=3 Forward qrcode-table-L -> CPI=4.758, hpm6=1545649, hpm7=520328 (+390246 = 3*130082).
