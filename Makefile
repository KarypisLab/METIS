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
    CONFIG_FLAGS += -DSHARED=1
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

all clean install:
	@if [ ! -f $(BUILDDIR)/Makefile ]; then \
		more BUILD.txt; \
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

.PHONY: config distclean all clean install uninstall remake dist
