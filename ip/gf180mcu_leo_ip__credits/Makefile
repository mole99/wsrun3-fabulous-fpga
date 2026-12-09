MAKEFILE_DIR := $(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))

PDK_ROOT ?= $(MAKEFILE_DIR)/../../gf180mcu
PDK ?= gf180mcuD
TOP ?= gf180mcu_leo_ip__credits

PRBOUNDARY = "0/0"
METAL5 = "81/0"
METAL4 = "46/0"
METAL3 = "42/0"
METAL2 = "36/0"
METAL1 = "34/0"
NDMY = "111/5" # comp nofill
PMNDMY = "152/5" # poly/metal nofill

all: logo drc
.PHONY: all

logo:
	python3 script/make_gds.py image/${TOP}.png gds/${TOP}.gds --cellname ${TOP} --merge --pixel-size 0.75 --width 293 --foreground ${METAL5} ${METAL4} ${METAL3} ${METAL2} ${METAL1} --boundary ${PRBOUNDARY} ${PMNDMY} \
	--lib lib/${TOP}.lib \
	--lef lef/${TOP}.lef \
	--vh  vh/${TOP}.vh
.PHONY: logo

drc:
	PDK_ROOT=${PDK_ROOT} PDK=${PDK} klayout -b -zz -r ${PDK_ROOT}/${PDK}/libs.tech/klayout/tech/drc/gf180mcu.drc -rd input=gds/${TOP}.gds -rd report=report.lyrdb -rd decks="all,-density"
.PHONY: drc
