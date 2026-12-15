# macOS (M1):  make && python3 make_ref.py 512 512 512 && ./bench -n 512
# Linux:       same; the 'accelerate' and NEON paths are compiled only where available.
CC ?= cc
CFLAGS ?= -O3 -std=c11 -Wall -Wextra -ffp-contract=off -DACCELERATE_NEW_LAPACK
UNAME := $(shell uname -s)
LDLIBS := -lm -lpthread
ifeq ($(UNAME),Darwin)
  LDLIBS += -framework Accelerate
  CFLAGS += -mcpu=apple-m1
endif
bench: bench.c kernels.c kernels.h
	$(CC) $(CFLAGS) -o $@ bench.c kernels.c $(LDLIBS)
clean:
	rm -f bench
.PHONY: clean
