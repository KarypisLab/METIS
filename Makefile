# Configuration options.
i64        = not-set
r64        = not-set
gdb        = not-set
werror     = not-set
lto        = not-set
assert     = not-set
assert2    = not-set
debug      = not-set
gprof      = not-set
valgrind   = not-set
openmp     = not-set
native     = not-set
shared     = not-set
cc         = not-set
prefix     = $(HOME)/local
gklib_path = $(HOME)/local


# Basically proxies everything to the builddir cmake.

BUILDDIR = build

# Process configuration options.
CONFIG_FLAGS = -DCMAKE_VERBOSE_MAKEFILE=1
ifneq ($(gklib_path), not-set)
    CONFIG_FLAGS += -DGKLIB_PATH="$(abspath $(gklib_path))"
endif
ifneq ($(prefix), not-set)
    CONFIG_FLAGS += -DCMAKE_INSTALL_PREFIX="$(abspath $(prefix))"
endif
ifneq ($(i64), not-set)
    ifeq ($(i64), 1)
        CONFIG_FLAGS += -DIDX64=ON
    else ifeq ($(i64), 0)
        CONFIG_FLAGS += -DIDX64=OFF
    else
        $(error Invalid value i64=$(i64). Use i64=1 for 64-bit integers or i64=0 for 32-bit integers)
    endif
endif
ifneq ($(r64), not-set)
    ifeq ($(r64), 1)
        CONFIG_FLAGS += -DREAL64=ON
    else ifeq ($(r64), 0)
        CONFIG_FLAGS += -DREAL64=OFF
    else
        $(error Invalid value r64=$(r64). Use r64=1 for 64-bit floats or r64=0 for 32-bit floats)
    endif
endif
ifneq ($(gdb), not-set)
    CONFIG_FLAGS += -DGDB=$(gdb)
endif
ifneq ($(werror), not-set)
    CONFIG_FLAGS += -DWERROR=$(werror)
endif
ifneq ($(lto), not-set)
    CONFIG_FLAGS += -DLTO=$(lto)
endif
ifneq ($(assert), not-set)
    CONFIG_FLAGS += -DASSERT=$(assert)
endif
ifneq ($(assert2), not-set)
    CONFIG_FLAGS += -DASSERT2=$(assert2)
endif
ifneq ($(debug), not-set)
    CONFIG_FLAGS += -DDEBUG=$(debug)
endif
ifneq ($(gprof), not-set)
    CONFIG_FLAGS += -DGPROF=$(gprof)
endif
ifneq ($(valgrind), not-set)
    CONFIG_FLAGS += -DVALGRIND=$(valgrind)
endif
ifneq ($(openmp), not-set)
    CONFIG_FLAGS += -DOPENMP=$(openmp)
endif
ifneq ($(native), not-set)
    CONFIG_FLAGS += -DNATIVE=$(native)
endif
ifneq ($(shared), not-set)
    CONFIG_FLAGS += -DSHARED=$(shared)
endif
ifneq ($(cc), not-set)
    CONFIG_FLAGS += -DCMAKE_C_COMPILER=$(cc)
endif

VERNUM=5.1.0
PKGNAME=metis-$(VERNUM)

define run-config
mkdir -p $(BUILDDIR)
cd $(BUILDDIR) && cmake "$(CURDIR)" $(CONFIG_FLAGS)
endef

# "make help" prints the options that "make config" accepts. "make config help"
# prints the same text and configures nothing: when help is one of the goals,
# every other goal on the command line gets an empty recipe.
ifneq ($(filter help,$(MAKECMDGOALS)),)

OTHERGOALS = $(filter-out help,$(MAKECMDGOALS))
ifneq ($(OTHERGOALS),)
$(OTHERGOALS):
	@:
endif

help:
	@echo "Usage: make config [option=value ...]"
	@echo ""
	@echo "Configures the METIS build under build/ and deletes any earlier"
	@echo "configuration. Run 'make' and 'make install' after it."
	@echo ""
	@echo "Build options:"
	@echo "  cc=[compiler]      The C compiler to use [default: chosen by CMake]"
	@echo "  prefix=[PATH]      The installation prefix [default: ~/local]"
	@echo "  gklib_path=[PATH]  The prefix where GKlib is installed, e.g., ~/local"
	@echo "                     and not ~/local/lib [default: ~/local]"
	@echo "  shared=1           Build a shared library instead of a static one"
	@echo "                     [default: static library]"
	@echo "  i64=1              Use 64-bit integers for idx_t"
	@echo "                     [default: i64=0, i.e., 32 bits]"
	@echo "  r64=1              Use 64-bit floating-point numbers for real_t"
	@echo "                     [default: r64=0, i.e., 32 bits]"
	@echo "  openmp=1           Build with OpenMP support [default: off]"
	@echo "  native=1           Compile with -march=native (GCC only). The binaries"
	@echo "                     may fail with an illegal-instruction error on a CPU"
	@echo "                     other than the one that built them [default: off]"
	@echo "  lto=1              Enable link-time optimization [default: off]"
	@echo ""
	@echo "Debugging options [default: all off]:"
	@echo "  gdb=1              Compile with -g and -Werror, and without -O3"
	@echo "  debug=1            Compile with -Og in place of -O3, and with -DDEBUG"
	@echo "  assert=1           Enable the assertions"
	@echo "  assert2=1          Enable the additional, very expensive assertions"
	@echo "  werror=1           Treat compiler warnings as errors"
	@echo "  gprof=1            Compile with -pg in place of -O3, for gprof"
	@echo "  valgrind=1         Compile for a generic x86-64 CPU (GCC only), so that"
	@echo "                     the binaries run under valgrind"
	@echo ""
	@echo "Example:"
	@echo "  make config cc=gcc prefix=~/local i64=1 shared=1"
	@echo ""
	@echo "Other commands: make, make install, make uninstall, make clean,"
	@echo "make distclean."

else

all clean install:
	@if [ ! -f $(BUILDDIR)/Makefile ]; then \
		echo "The build is not configured. Run 'make config' first;"; \
		echo "'make config help' prints the options that it accepts."; \
	else \
	  	make -C $(BUILDDIR) $@ $(MAKEFLAGS); \
	fi

uninstall:
	xargs rm < $(BUILDDIR)/install_manifest.txt

config: distclean
	$(run-config)

distclean:
	rm -rf $(BUILDDIR)

remake:
	find . -name CMakeLists.txt -exec touch {} ';'

dist:
	utils/mkdist.sh $(PKGNAME)

endif

.PHONY: config distclean all clean install uninstall remake dist help
