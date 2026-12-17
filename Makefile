# NEXORA ORACLE - OpenOrbis PS4 build
TITLE       := NEXORA ORACLE
VERSION     := 0.1.0
TITLE_ID    := NEXR00001
CONTENT_ID  := IV0000-NEXR00001_00-NEXORAORACLE0000

TOOLCHAIN   := $(OO_PS4_TOOLCHAIN)

ifeq ($(strip $(TOOLCHAIN)),)
$(error OO_PS4_TOOLCHAIN is not set)
endif

UNAME_S := $(shell uname -s)

ifeq ($(UNAME_S),Linux)
CDIR := linux
else ifeq ($(UNAME_S),Darwin)
CDIR := macos
else
$(error Unsupported host OS: $(UNAME_S))
endif

CC          := clang-18
CXX         := clang++-18
LD          := ld.lld-18

BIN         := $(TOOLCHAIN)/bin/$(CDIR)
BUILD_DIR   := build
SOURCE_DIR  := src

LIBS := \
-lc \
-lkernel \
-lc++ \
-lSceUserService \
-lSceVideoOut \
-lSceAudioOut \
-lScePad \
-lSceSysmodule \
-lSDL2

CXXFLAGS := \
--target=x86_64-pc-freebsd12-elf \
-fPIC \
-funwind-tables \
-c \
-O2 \
-Wall \
-Wextra \
-isysroot $(TOOLCHAIN) \
-isystem $(TOOLCHAIN)/include \
-isystem $(TOOLCHAIN)/include/c++/v1

LDFLAGS := \
-m elf_x86_64 \
-pie \
--script $(TOOLCHAIN)/link.x \
--eh-frame-hdr \
-L$(TOOLCHAIN)/lib \
$(LIBS) \
$(TOOLCHAIN)/lib/crt1.o

SOURCES := $(wildcard $(SOURCE_DIR)/*.cpp)
OBJECTS := $(patsubst $(SOURCE_DIR)/%.cpp,$(BUILD_DIR)/%.o,$(SOURCES))
LIBMODULES := $(wildcard sce_module/*.prx)

.PHONY: all clean

all: $(CONTENT_ID).pkg

$(BUILD_DIR):
	mkdir -p $@

$(BUILD_DIR)/%.o: $(SOURCE_DIR)/%.cpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) -o $@ $<

eboot.bin: $(OBJECTS)
	@test -n "$(OBJECTS)" || (echo "No C++ sources found"; exit 1)
	$(LD) $(OBJECTS) -o $(BUILD_DIR)/NEXORA-ORACLE.elf $(LDFLAGS)
	$(BIN)/create-fself \
	-in=$(BUILD_DIR)/NEXORA-ORACLE.elf \
	-out=$(BUILD_DIR)/NEXORA-ORACLE.oelf \
	--eboot eboot.bin \
	--paid 0x3800000000000011

sce_sys/param.sfo: Makefile
	mkdir -p sce_sys
	$(BIN)/PkgTool.Core sfo_new $@
	$(BIN)/PkgTool.Core sfo_setentry $@ APP_TYPE --type Integer --maxsize 4 --value 1
	$(BIN)/PkgTool.Core sfo_setentry $@ APP_VER --type Utf8 --maxsize 8 --value '$(VERSION)'
	$(BIN)/PkgTool.Core sfo_setentry $@ ATTRIBUTE --type Integer --maxsize 4 --value 0
	$(BIN)/PkgTool.Core sfo_setentry $@ CATEGORY --type Utf8 --maxsize 4 --value gd
	$(BIN)/PkgTool.Core sfo_setentry $@ CONTENT_ID --type Utf8 --maxsize 48 --value '$(CONTENT_ID)'
	$(BIN)/PkgTool.Core sfo_setentry $@ DOWNLOAD_DATA_SIZE --type Integer --maxsize 4 --value 0
	$(BIN)/PkgTool.Core sfo_setentry $@ SYSTEM_VER --type Integer --maxsize 4 --value 0
	$(BIN)/PkgTool.Core sfo_setentry $@ TITLE --type Utf8 --maxsize 128 --value '$(TITLE)'
	$(BIN)/PkgTool.Core sfo_setentry $@ TITLE_ID --type Utf8 --maxsize 12 --value '$(TITLE_ID)'
	$(BIN)/PkgTool.Core sfo_setentry $@ VERSION --type Utf8 --maxsize 8 --value '$(VERSION)'

pkg.gp4: eboot.bin sce_sys/about/right.prx sce_sys/param.sfo sce_sys/icon0.png $(LIBMODULES)
	$(BIN)/create-gp4 -out $@ --content-id=$(CONTENT_ID) --files "$^"

$(CONTENT_ID).pkg: pkg.gp4
	$(BIN)/PkgTool.Core pkg_build $< .

clean:
	rm -rf $(BUILD_DIR)
	rm -f eboot.bin pkg.gp4 $(CONTENT_ID).pkg
	rm -f sce_sys/param.sfo
