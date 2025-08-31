# Makefile
# Build script for FPGA GPU driver and test programs

CC = gcc
CFLAGS = -Wall -O2
LDFLAGS = -shared
LIB = libdriver.so
SRCS = driver.c
OBJS = $(SRCS:.c=.o)
TESTS = test_triangle test_texture

all: $(LIB) $(TESTS)

$(LIB): $(OBJS)
	$(CC) $(LDFLAGS) -o $@ $^

%.o: %.c
	$(CC) $(CFLAGS) -c -o $@ $<

test_triangle: test_triangle.c
	$(CC) $(CFLAGS) -o $@ $< -L. -ldriver

test_texture: test_texture.c
	$(CC) $(CFLAGS) -o $@ $< -L. -ldriver

clean:
	rm -f $(OBJS) $(LIB) $(TESTS)

.PHONY: all clean