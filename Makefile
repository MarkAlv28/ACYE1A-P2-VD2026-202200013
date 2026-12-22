AS = aarch64-linux-gnu-as
LD = aarch64-linux-gnu-ld
QEMU = qemu-aarch64

SRC = $(wildcard src/*.s)
OBJ = $(patsubst src/%.s,build/%.o,$(SRC))

TARGET = build/editor_bmp

.PHONY: all run clean

all: $(TARGET)

$(TARGET): $(OBJ)
	$(LD) -o $@ $^

build/%.o: src/%.s include/constantes.inc
	mkdir -p build
	$(AS) -g -o $@ $<

run: all
	$(QEMU) $(TARGET)

clean:
	rm -rf build