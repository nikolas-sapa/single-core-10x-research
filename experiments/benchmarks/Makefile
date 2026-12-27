CC ?= cc
CFLAGS_O0 = -O0
CFLAGS_O2 = -O2 -ffast-math -funroll-loops

all: bench_o0 bench_o2

bench_o0: bench.c
	$(CC) $(CFLAGS_O0) -o $@ bench.c

bench_o2: bench.c
	$(CC) $(CFLAGS_O2) -o $@ bench.c

clean:
	rm -f bench_o0 bench_o2
