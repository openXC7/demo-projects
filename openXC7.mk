# The release package from openXC7/distribution (a .tgz per platform, unpacked
# anywhere and put on PATH) is laid out differently from a toolchain-nix or
# toolchain-installer prefix: its nextpnr-xilinx takes --device and finds its
# own prebuilt chipdb-<die>.bin, it has no fpga-as, and the prjxray database is
# in share/nextpnr/external/prjxray-db.  It is recognised by the BUILD-INFO.json
# at its root and the chipdb directory of the engine.  Set OPENXC7_RELEASE=0 to
# force the prefix flow, or OPENXC7_RELEASE=1 with OPENXC7_RELEASE_DIR to force
# the release flow.
NEXTPNR_XILINX_BIN := $(shell command -v nextpnr-xilinx 2>/dev/null)
OPENXC7_RELEASE_DIR ?= $(if ${NEXTPNR_XILINX_BIN},$(abspath $(dir $(realpath ${NEXTPNR_XILINX_BIN}))..))
OPENXC7_RELEASE ?= $(if $(and $(wildcard ${OPENXC7_RELEASE_DIR}/BUILD-INFO.json),$(wildcard ${OPENXC7_RELEASE_DIR}/share/nextpnr/himbaechel/xilinx)),1,0)

ifeq (${OPENXC7_RELEASE},1)
PRJXRAY_DB_DIR ?= ${OPENXC7_RELEASE_DIR}/share/nextpnr/external/prjxray-db
# Run the package's own tools, not whichever copies come first on PATH.
OPENXC7_RELEASE_BIN = ${OPENXC7_RELEASE_DIR}/bin
else
NEXTPNR_XILINX_DIR ?= /snap/openxc7/current/opt/nextpnr-xilinx
PRJXRAY_DB_DIR ?= ${NEXTPNR_XILINX_DIR}/external/prjxray-db
endif

# The engine's chip database generator and assembler.  Both are part of the
# openXC7/nextpnr toolchain; the archived nextpnr-xilinx line (0.9.x) has
# neither, and a prefix from it otherwise fails here with a bare `python3: can't
# open file` or `fpga-as: command not found`.
XILINX_GEN = ${NEXTPNR_XILINX_DIR}/share/nextpnr/himbaechel/uarch/xilinx/gen/xilinx_gen.py
BBASM = ${NEXTPNR_XILINX_DIR}/bin/bbasm

DBPART = $(shell echo ${PART} | sed -e 's/-[0-9]//g')
SPEEDGRADE = $(shell echo ${PART} | sed -e 's/.*\-\([0-9]\)/\1/g')

CHIPDB ?= ../chipdb/
ifeq ($(CHIPDB),)
CHIPDB = ../chipdb/
endif

TOP ?= ${PROJECT}
TOP_MODULE ?= ${TOP}
TOP_VERILOG ?= ${TOP}.v

PNR_DEBUG ?= # --verbose --debug

# Extra fpga-as options, like PNR_ARGS for nextpnr. For a design that boots from
# SPI flash, the bitstream can tell the device to read the rest of the flash
# faster, as Vivado's BITSTREAM.CONFIG.* properties do:
#   --spi_buswidth=1|2|4  SPI_BUSWIDTH: x2/x4 reads after the bitstream start
#   --spi_32bit_addr      SPI_32BIT_ADDR: 4-byte addresses, for flash > 16 MB
#   --configrate=MHZ      CONFIGRATE: master CCLK rate, one of 3, 6, 9, 12, 16,
#                         22, 26, 33, 40, 50 or 66 MHz (default 3)
# e.g. FPGA_AS_ARGS = --spi_buswidth=4 --configrate=33 in a project Makefile.
# Check that the board's flash supports the bus width and clock rate first.
# Such a bitstream still loads over JTAG. The options need fpga-as from
# fpga-assembler a0f32fad or later.
FPGA_AS_ARGS ?=

BOARD ?= UNKNOWN
JTAG_LINK ?= --board ${BOARD}

XDC ?= ${PROJECT}.xdc

# fpga-as writes its target through a shell redirection, so a failure part-way
# leaves a truncated .bit that is NEWER than its prerequisite. The next make then
# skips regenerating it, and a truncated bitstream flashes, reports done 1, and
# the board does nothing -- done 1 means configuration completed, not that the
# design works. A CI matrix that checks only "was a .bit produced" reports green
# on exactly this.
#
# .DELETE_ON_ERROR makes make remove a target whose recipe failed, so the next
# run rebuilds it instead of building on top of the wreckage. It covers .fasm,
# .json and .bit as well, at no cost when nothing fails.
.DELETE_ON_ERROR:

.PHONY: all
all: ${PROJECT}.bit

.PHONY: program
program: ${PROJECT}.bit
	openFPGALoader ${JTAG_LINK} --bitstream $<

${PROJECT}.json: ${TOP_VERILOG} ${ADDITIONAL_SOURCES}
	yosys -p "synth_xilinx -flatten -abc9 ${SYNTH_OPTS} -arch xc7 -top ${TOP_MODULE}; write_json ${PROJECT}.json" $< ${ADDITIONAL_SOURCES}

# The chip database only needs to be generated once
# that is why we don't clean it with make clean.
#
# The engine generates a database per DIE, not per part, so derive the die
# from PART with the same device class the parser uses -- including its
# aliases: xc7a35t is served by the xc7a50t database and xc7z007s by
# xc7z010's.  CI pre-builds the databases and points CHIPDB at that
# directory, so this rule never fires there; in a devshell CHIPDB is unset
# and the database is built here on first use.
${CHIPDB}/${DBPART}.bin:
	@test -f "${XILINX_GEN}" || { \
	    printf '%s\n' \
	        "error: ${XILINX_GEN} not found." \
	        "  NEXTPNR_XILINX_DIR is \"${NEXTPNR_XILINX_DIR}\"." \
	        "  openXC7.mk generates the chip database with the openXC7/nextpnr" \
	        "  engine. Source the toolchain's export.sh (for a source build:" \
	        "  'source /opt/openxc7/export.sh') or rebuild the prefix with the" \
	        "  current toolchain-installer; a nextpnr-xilinx 0.9.x prefix has" \
	        "  no xilinx_gen.py." >&2; \
	    exit 1; \
	}
	@test -d "${PRJXRAY_DB_DIR}/${FAMILY}" || { \
	    printf '%s\n' \
	        "error: ${PRJXRAY_DB_DIR}/${FAMILY} is not a directory." \
	        "  Source the toolchain's export.sh or set PRJXRAY_DB_DIR to the" \
	        "  prjxray database for the ${FAMILY} family." >&2; \
	    exit 1; \
	}
	@test -x "${BBASM}" || { \
	    printf '%s\n' \
	        "error: ${BBASM} not found or not executable." \
	        "  Source the toolchain's export.sh or rebuild the prefix with the" \
	        "  current toolchain-installer." >&2; \
	    exit 1; \
	}
	mkdir -p ${CHIPDB}
	DIE=$$(echo ${PART} | sed -E 's/^(xc7z007s|xc7z012s|xc7z014s|xc7[azks][0-9]+t?|xc7vx[0-9]+t?).*/\1/'); \
	if [ "$$DIE" = xc7a35t ]; then DIE=xc7a50t; fi; \
	if [ "$$DIE" = xc7z007s ]; then DIE=xc7z010; fi; \
	echo "generating chipdb for $$DIE (${PART})"; \
	python3 ${XILINX_GEN} --xray ${PRJXRAY_DB_DIR}/${FAMILY} --device $$DIE --bba ${DBPART}.bba
	${BBASM} -l ${DBPART}.bba ${CHIPDB}/${DBPART}.bin
	rm -f ${DBPART}.bba

ifeq (${OPENXC7_RELEASE},1)
# The release's nextpnr-xilinx picks the chipdb from the part name, so there is
# no chipdb to generate, and the XDC and FASM files are himbaechel options.
${PROJECT}.fasm: ${PROJECT}.json ${XDC}
	@if grep -A6 '"${PART}": {' "${OPENXC7_RELEASE_DIR}/share/nextpnr/himbaechel/xilinx/XILINX-PARTS-INVENTORY.json" 2>/dev/null | grep -q '"generated": false'; then \
	    printf '%s\n' \
	        "error: this release package has no chip database for ${PART}." \
	        "  ${OPENXC7_RELEASE_DIR}/share/nextpnr/himbaechel/xilinx/XILINX-PARTS-INVENTORY.json" \
	        "  lists it with \"generated\": false. Build it with the toolchain-nix" \
	        "  or toolchain-installer flow instead (OPENXC7_RELEASE=0)." >&2; \
	    exit 1; \
	fi
	${OPENXC7_RELEASE_BIN}/nextpnr-xilinx --device ${PART} -o xdc=${XDC} -o fasm=$@ --json ${PROJECT}.json ${PNR_ARGS} ${PNR_DEBUG}
else
${PROJECT}.fasm: ${PROJECT}.json ${CHIPDB}/${DBPART}.bin ${XDC}
	nextpnr-xilinx --chipdb ${CHIPDB}/${DBPART}.bin --xdc ${XDC} --json ${PROJECT}.json --fasm $@ ${PNR_ARGS} ${PNR_DEBUG}
endif
	
# fpga-as assembles the FASM into the bitstream in one process, where
# fasm2frames and xc7frames2bit needed two plus the .frames file between them.
# Its frames match that pair's on the designs in this repo -- artix7, kintex7,
# spartan7 and zynq7, compared frame by frame through its --dump_frames_file,
# bar two words in each of two transceiver frames of
# litex-sata-alientek-davincipro -- and it is 9x to 120x faster doing it.
ifeq (${OPENXC7_RELEASE},1)
# The release has no fpga-as. It assembles with fasm2frames and xc7frames2bit,
# the two steps fpga-as replaced. FPGA_AS_ARGS goes to xc7frames2bit, which
# takes the same --spi_buswidth, --spi_32bit_addr and --configrate options since
# openXC7/prjxray#115; a release built before that rejects them.
${PROJECT}.frames: ${PROJECT}.fasm
	${OPENXC7_RELEASE_BIN}/fasm2frames --part ${PART} --db-root ${PRJXRAY_DB_DIR}/${FAMILY} $< > $@

${PROJECT}.bit: ${PROJECT}.frames
	${OPENXC7_RELEASE_BIN}/xc7frames2bit --part_file ${PRJXRAY_DB_DIR}/${FAMILY}/${PART}/part.yaml --part_name ${PART} ${FPGA_AS_ARGS} --frm_file $< --output_file $@
else
${PROJECT}.bit: ${PROJECT}.fasm
	@test -d "${PRJXRAY_DB_DIR}/${FAMILY}" || { \
	    printf '%s\n' \
	        "error: ${PRJXRAY_DB_DIR}/${FAMILY} is not a directory." \
	        "  fpga-as reads the prjxray database. Source the toolchain's" \
	        "  export.sh or set PRJXRAY_DB_DIR to the database for ${FAMILY}." >&2; \
	    exit 1; \
	}
	@command -v fpga-as >/dev/null 2>&1 || { \
	    printf '%s\n' \
	        "error: fpga-as not found on PATH." \
	        "  openXC7.mk assembles the bitstream with fpga-as from the" \
	        "  openXC7/nextpnr toolchain. Source its export.sh (for a source" \
	        "  build: 'source /opt/openxc7/export.sh'). toolchain-installer" \
	        "  release 1.0.0 and older predate fpga-as; build the prefix from" \
	        "  its current main branch." >&2; \
	    exit 1; \
	}
	fpga-as --prjxray_db_path=${PRJXRAY_DB_DIR}/${FAMILY} --part ${PART} ${FPGA_AS_ARGS} $< > $@
endif

.PHONY: clean
clean:
	@rm -f *.bit
	@rm -f *.frames
	@rm -f *.fasm
	@rm -f *.json

.PHONY: pnrclean
pnrclean:
	rm *.fasm *.frames *.bit
