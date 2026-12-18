CHANT ?= chant
CC ?= gcc
CFLAGS := -std=c99 -O2 -Wall -Wextra -Werror -DCHS_MATH_CLI

LIB_FILES := $(wildcard lib/*.chs)
TEST_FILES := $(wildcard tests/*.chs)

.PHONY: all runtime check audit fmt test test-sanitize bench quickstart clean

all: runtime check test

runtime:
	$(CC) $(CFLAGS) runtime/chs_math.c -o chs_math_rt -lm

fmt:
	$(CHANT) fmt --check $(LIB_FILES) $(TEST_FILES) examples/quickstart.chs benchmarks/bench_math.chs

check:
	@for f in $(LIB_FILES) $(TEST_FILES) examples/quickstart.chs benchmarks/bench_math.chs; do \
		$(CHANT) check "$$f" || exit 1; \
	done

audit:
	@for f in $(LIB_FILES); do \
		$(CHANT) check --audit "$$f" || exit 1; \
	done

test:
	@for f in $(TEST_FILES); do \
		$(CHANT) test "$$f" || exit 1; \
	done

test-sanitize:
	@for f in $(TEST_FILES); do \
		$(CHANT) test --sanitize "$$f" || exit 1; \
	done

quickstart:
	$(CHANT) run examples/quickstart.chs

bench:
	$(CHANT) build benchmarks/bench_math.chs --release --stats -o benchmarks/bench_math
	./benchmarks/bench_math

clean:
	rm -f chs_math_rt examples/quickstart benchmarks/bench_math
