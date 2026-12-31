# Generate the metis.h that the build uses and that gets installed. It is
# include/metis.h with the definitions of IDXTYPEWIDTH and REALTYPEWIDTH
# prepended, so the installed header records the widths of idx_t and real_t
# that the library was built with. The widths come from the IDX64 and REAL64
# options of the top-level CMakeLists.txt (issue #123).
if(IDX64)
  set(METIS_IDXTYPEWIDTH 64)
else()
  set(METIS_IDXTYPEWIDTH 32)
endif()
if(REAL64)
  set(METIS_REALTYPEWIDTH 64)
else()
  set(METIS_REALTYPEWIDTH 32)
endif()
message(STATUS "METIS: IDXTYPEWIDTH=${METIS_IDXTYPEWIDTH}, REALTYPEWIDTH=${METIS_REALTYPEWIDTH}")

set(metis_h_in "${CMAKE_CURRENT_SOURCE_DIR}/metis.h")
set(metis_h_out "${METIS_XINCLUDE_DIR}/metis.h")
file(READ "${metis_h_in}" metis_h_body)

# Earlier build instructions asked the user to uncomment the two definitions
# in include/metis.h by hand. Such a definition comes after the generated one
# and overrides it, so stop when it disagrees with the selected option.
foreach(width IDXTYPEWIDTH REALTYPEWIDTH)
  if(metis_h_body MATCHES "(^|\n)[ \t]*#[ \t]*define[ \t]+${width}[ \t]+([0-9]+)")
    if(NOT CMAKE_MATCH_2 STREQUAL "${METIS_${width}}")
      message(FATAL_ERROR
        "include/metis.h defines ${width} as ${CMAKE_MATCH_2}, but the "
        "configuration selects ${METIS_${width}}. Comment out that definition "
        "in include/metis.h and select the widths with the IDX64 and REAL64 "
        "options instead (e.g., cmake -DIDX64=ON -DREAL64=ON).")
    endif()
  endif()
endforeach()

# Write the header only when its content changes, so re-running CMake with
# the same widths does not trigger a rebuild of every source file.
set(metis_h_new "#define IDXTYPEWIDTH ${METIS_IDXTYPEWIDTH}\n#define REALTYPEWIDTH ${METIS_REALTYPEWIDTH}\n${metis_h_body}")
set(metis_h_old "")
if(EXISTS "${metis_h_out}")
  file(READ "${metis_h_out}" metis_h_old)
endif()
if(NOT metis_h_new STREQUAL metis_h_old)
  file(WRITE "${metis_h_out}" "${metis_h_new}")
endif()

# Re-run CMake, and with it this generation step, when include/metis.h changes.
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${metis_h_in}")

if(METIS_INSTALL)
  install(FILES "${metis_h_out}" DESTINATION include)
endif()
