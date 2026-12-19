CFLAGS = -std=gnu11 -Wall -Wextra -Wno-unused-parameter -pedantic -g -Idsa -Iutil -Inet
CXXSTD = -std=c++17
CXXFLAGS = $(CXXSTD) -Wall -Wextra -pedantic -g
BENCH_FLAGS = -O2 -Iperfo/c
GO = go

TESTS = test_arena test_bloom test_csv test_fifo test_filez test_hashmap \
        test_linkedlist test_pool test_socket test_stringz test_vector

ifeq ($(SANITIZE),1)
TEST_BUILD_DIR = build/sanitize
TEST_FLAGS = -fsanitize=address,undefined -fno-sanitize-recover=undefined \
             -fno-omit-frame-pointer
else
TEST_BUILD_DIR = build
endif

.PHONY: all test bench potholez $(TESTS)

all: test potholez

test: $(TESTS)

bench:
	python3 perfo/bench.py $(BENCH_ARGS)

build build/sanitize:
	mkdir -p $@

potholez: build/potholez
build/potholez: game/potholez.c util/arena.h util/filez.h util/stringz.h \
                dsa/fifo.h dsa/hashmap.h dsa/vector.h | build
	$(CC) $(CFLAGS) game/potholez.c -o build/potholez

# Unit tests

$(TESTS): %: $(TEST_BUILD_DIR)/%

$(addprefix $(TEST_BUILD_DIR)/,$(TESTS)): $(TEST_BUILD_DIR)/%: tests/%.c Makefile | $(TEST_BUILD_DIR)
	$(CC) $(CFLAGS) $(TEST_FLAGS) $< -o $@ $(TEST_LIBS)

$(TEST_BUILD_DIR)/test_arena: util/arena.h
$(TEST_BUILD_DIR)/test_bloom: dsa/bloom.h
$(TEST_BUILD_DIR)/test_bloom: TEST_LIBS = -lm
$(TEST_BUILD_DIR)/test_csv: util/csv.h util/filez.h util/stringz.h
$(TEST_BUILD_DIR)/test_fifo: dsa/fifo.h
$(TEST_BUILD_DIR)/test_filez: util/filez.h util/stringz.h
$(TEST_BUILD_DIR)/test_hashmap: dsa/hashmap.h
$(TEST_BUILD_DIR)/test_linkedlist: dsa/linkedlist.h dsa/fifo.h
$(TEST_BUILD_DIR)/test_pool: util/pool.h dsa/fifo.h
$(TEST_BUILD_DIR)/test_socket: net/socket.h
$(TEST_BUILD_DIR)/test_stringz: util/stringz.h
$(TEST_BUILD_DIR)/test_vector: dsa/vector.h

# C benchmarks

build/bench_main.o: perfo/c/bench_main_linux.c perfo/c/bench.h | build
	$(CC) $(CFLAGS) $(BENCH_FLAGS) -c perfo/c/bench_main_linux.c -o build/bench_main.o

build/bench_arena: perfo/c/bench_arena.c util/arena.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_arena.c build/bench_main.o -o build/bench_arena

build/bench_csv: perfo/c/bench_csv.c util/csv.h util/filez.h util/stringz.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_csv.c build/bench_main.o -o build/bench_csv

build/bench_fifo: perfo/c/bench_fifo.c dsa/fifo.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_fifo.c build/bench_main.o -o build/bench_fifo

build/bench_filez: perfo/c/bench_filez.c util/filez.h util/stringz.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_filez.c build/bench_main.o -o build/bench_filez

build/bench_hashmap: perfo/c/bench_hashmap.c dsa/hashmap.h util/stringz.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_hashmap.c build/bench_main.o -o build/bench_hashmap

build/bench_linkedlist: perfo/c/bench_linkedlist.c dsa/linkedlist.h dsa/fifo.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_linkedlist.c build/bench_main.o -o build/bench_linkedlist

build/bench_pool: perfo/c/bench_pool.c util/pool.h dsa/fifo.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_pool.c build/bench_main.o -o build/bench_pool

build/bench_socket: perfo/c/bench_socket.c net/socket.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_socket.c build/bench_main.o -o build/bench_socket

build/bench_stringz: perfo/c/bench_stringz.c util/stringz.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_stringz.c build/bench_main.o -o build/bench_stringz

build/bench_vector: perfo/c/bench_vector.c dsa/vector.h build/bench_main.o
	$(CC) $(CFLAGS) $(BENCH_FLAGS) perfo/c/bench_vector.c build/bench_main.o -o build/bench_vector

# C++ benchmarks

build/bench_arena_cpp: perfo/cpp/bench_arena.cpp build/bench_main.o
	$(CXX) $(CXXFLAGS) $(BENCH_FLAGS) perfo/cpp/bench_arena.cpp build/bench_main.o -o build/bench_arena_cpp

build/bench_fifo_cpp: perfo/cpp/bench_fifo.cpp build/bench_main.o
	$(CXX) $(CXXFLAGS) $(BENCH_FLAGS) perfo/cpp/bench_fifo.cpp build/bench_main.o -o build/bench_fifo_cpp

build/bench_filez_cpp: perfo/cpp/bench_filez.cpp build/bench_main.o
	$(CXX) $(CXXFLAGS) $(BENCH_FLAGS) perfo/cpp/bench_filez.cpp build/bench_main.o -o build/bench_filez_cpp

build/bench_hashmap_cpp: perfo/cpp/bench_hashmap.cpp build/bench_main.o
	$(CXX) $(CXXFLAGS) $(BENCH_FLAGS) perfo/cpp/bench_hashmap.cpp build/bench_main.o -o build/bench_hashmap_cpp

build/bench_linkedlist_cpp: perfo/cpp/bench_linkedlist.cpp build/bench_main.o
	$(CXX) $(CXXFLAGS) $(BENCH_FLAGS) perfo/cpp/bench_linkedlist.cpp build/bench_main.o -o build/bench_linkedlist_cpp

build/bench_pool_cpp: perfo/cpp/bench_pool.cpp build/bench_main.o
	$(CXX) $(CXXFLAGS) $(BENCH_FLAGS) perfo/cpp/bench_pool.cpp build/bench_main.o -o build/bench_pool_cpp

build/bench_stringz_cpp: private CXXSTD = -std=c++23
build/bench_stringz_cpp: perfo/cpp/bench_stringz.cpp build/bench_main.o
	$(CXX) $(CXXFLAGS) $(BENCH_FLAGS) perfo/cpp/bench_stringz.cpp build/bench_main.o -o build/bench_stringz_cpp

build/bench_vector_cpp: perfo/cpp/bench_vector.cpp build/bench_main.o
	$(CXX) $(CXXFLAGS) $(BENCH_FLAGS) perfo/cpp/bench_vector.cpp build/bench_main.o -o build/bench_vector_cpp

# Go benchmarks

build/bench_csv_go: go.mod perfo/go/internal/bench/bench.go perfo/go/internal/bench/clock_linux.go perfo/go/csv/bench_csv.go | build
	$(GO) build -o build/bench_csv_go ./perfo/go/csv

build/bench_fifo_go: go.mod perfo/go/internal/bench/bench.go perfo/go/internal/bench/clock_linux.go perfo/go/fifo/bench_fifo.go | build
	$(GO) build -o build/bench_fifo_go ./perfo/go/fifo

build/bench_filez_go: go.mod perfo/go/internal/bench/bench.go perfo/go/internal/bench/clock_linux.go perfo/go/filez/bench_filez.go | build
	$(GO) build -o build/bench_filez_go ./perfo/go/filez

build/bench_hashmap_go: go.mod perfo/go/internal/bench/bench.go perfo/go/internal/bench/clock_linux.go perfo/go/hashmap/bench_hashmap.go | build
	$(GO) build -o build/bench_hashmap_go ./perfo/go/hashmap

build/bench_linkedlist_go: go.mod perfo/go/internal/bench/bench.go perfo/go/internal/bench/clock_linux.go perfo/go/linkedlist/bench_linkedlist.go | build
	$(GO) build -o build/bench_linkedlist_go ./perfo/go/linkedlist

build/bench_pool_go: go.mod perfo/go/internal/bench/bench.go perfo/go/internal/bench/clock_linux.go perfo/go/pool/bench_pool.go | build
	$(GO) build -o build/bench_pool_go ./perfo/go/pool

build/bench_socket_go: go.mod perfo/go/internal/bench/bench.go perfo/go/internal/bench/clock_linux.go perfo/go/socket/bench_socket.go | build
	$(GO) build -o build/bench_socket_go ./perfo/go/socket

build/bench_stringz_go: go.mod perfo/go/internal/bench/bench.go perfo/go/internal/bench/clock_linux.go perfo/go/stringz/bench_stringz.go | build
	$(GO) build -o build/bench_stringz_go ./perfo/go/stringz

build/bench_vector_go: go.mod perfo/go/internal/bench/bench.go perfo/go/internal/bench/clock_linux.go perfo/go/vector/bench_vector.go | build
	$(GO) build -o build/bench_vector_go ./perfo/go/vector
