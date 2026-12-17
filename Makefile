# NEXORA ORACLE - OpenOrbis PS4 build
TITLE       := NEXORA ORACLE
VERSION     := 0.1.0
TITLE_ID    := NEXR00001
CONTENT_ID  := IV0000-NEXR00001_00-NEXORAORACLE0000

TOOLCHAIN   := $(OO_PS4_TOOLCHAIN)
ifeq ($(strip $(TOOLCHAIN)),)
$(error OO_PS4_TOOLCHAIN is not set)
endif

CC          := clang
CXX         := clang++
LD          := ld.lld
CDIR        := $(TOOLCHAIN)/bin/linux
BUILD_DIR   := build
SOURCE_DIR  := src
LIBS        := -lc -lkernel -lc++ -lSceUserService -lSceVideoOut -lSceAudioOut -lScePad -lSceSysmodule -lSDL2
CXXFLAGS    := --target=x86_64-pc-freebsd12-elf -fPIC -funwind-tables -c -O2 -Wall -Wextra -I$(TOOLCHAIN)/include -I$(TOOLCHAIN)/include/c++/v1
LDFLAGS     := -m elf_x86_64 -pie --script $(TOOLCHAIN)/link.x --eh-frame-hdr -L$(TOOLCHAIN)/lib $(LIBS) $(TOOLCHAIN)/lib/crt1.o

SOURCES     := $(wildcard $(SOURCE_DIR)/*.cpp)
OBJECTS     := $(patsubst $(SOURCE_DIR)/%.cpp,$(BUILD_DIR)/%.o,$(SOURCES))
MODULES     := $(wildcard sce_module/*)

.PHONY: all clean
all: $(CONTENT_ID).pkg

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/%.o: $(SOURCE_DIR)/%.cpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) -o $@ $<

eboot.bin: $(OBJECTS)
	$(LD) $(OBJECTS) -o $(BUILD_DIR)/NEXORA-ORACLE.elf $(LDFLAGS)
	$(CDIR)/create-fself -in=$(BUILD_DIR)/NEXORA-ORACLE.elf -out=$(BUILD_DIR)/NEXORA-ORACLE.oelf --eboot eboot.bin --paid 0x3800000000000011

sce_sys/param.sfo: Makefile
	mkdir -p sce_sys
	$(CDIR)/PkgTool.Core sfo_new $@
	$(CDIR)/PkgTool.Core sfo_setentry $@ APP_TYPE --type Integer --maxsize 4 --value 1
	$(CDIR)/PkgTool.Core sfo_setentry $@ APP_VER --type Utf8 --maxsize 8 --value '$(VERSION)'
	$(CDIR)/PkgTool.Core sfo_setentry $@ ATTRIBUTE --type Integer --maxsize 4 --value 0
	$(CDIR)/PkgTool.Core sfo_setentry $@ CATEGORY --type Utf8 --maxsize 4 --value gd
	$(CDIR)/PkgTool.Core sfo_setentry $@ CONTENT_ID --type Utf8 --maxsize 48 --value '$(CONTENT_ID)'
	$(CDIR)/PkgTool.Core sfo_setentry $@ DOWNLOAD_DATA_SIZE --type Integer --maxsize 4 --value 0
	$(CDIR)/PkgTool.Core sfo_setentry $@ SYSTEM_VER --type Integer --maxsize 4 --value 0
	$(CDIR)/PkgTool.Core sfo_setentry $@ TITLE --type Utf8 --maxsize 128 --value '$(TITLE)'
	$(CDIR)/PkgTool.Core sfo_setentry $@ TITLE_ID --type Utf8 --maxsize 12 --value '$(TITLE_ID)'
	$(CDIR)/PkgTool.Core sfo_setentry $@ VERSION --type Utf8 --maxsize 8 --value '$(VERSION)'

pkg.gp4: eboot.bin sce_sys/param.sfo sce_sys/icon0.png sce_sys/about/right.sprx $(MODULES)
	$(CDIR)/create-gp4 -out $@ --content-id=$(CONTENT_ID) --files "$^"

$(CONTENT_ID).pkg: pkg.gp4
	$(CDIR)/PkgTool.Core pkg_build $< .

clean:
	rm -rf $(BUILD_DIR) eboot.bin pkg.gp4 $(CONTENT_ID).pkg sce_sys/param.sfo
