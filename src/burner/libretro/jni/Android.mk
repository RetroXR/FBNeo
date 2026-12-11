LOCAL_PATH := $(call my-dir)

MAIN_FBNEO_DIR := $(LOCAL_PATH)/../../..

INCLUDE_CPLUSPLUS11_FILES := 0
INCLUDE_7Z_SUPPORT        := 1
INCLUDE_CHD_SUPPORT       := 1
# it seems libretro chd implementation won't work with this core
CHD_LIBRETRO              := 0
EXTERNAL_ZLIB             := 0
BUILD_X64_EXE             := 0
WANT_NEOGEOCD             := 0
HAVE_NEON                 := 0
USE_CYCLONE               := 0
SUPPORT_LARGE_FILES       := 1

ifeq ($(TARGET_ARCH_ABI),armeabi-v7a)
  HAVE_NEON               := 1
  # see https://github.com/finalburnneo/FBNeo/issues/2201
  SUPPORT_LARGE_FILES     := 0
endif

ifeq ($(TARGET_ARCH_ABI),x86)
  # see https://github.com/finalburnneo/FBNeo/issues/2201
  SUPPORT_LARGE_FILES     := 0
endif

CFLAGS      :=
CXXFLAGS    :=
LDFLAGS     :=
SOURCES_C   :=
SOURCES_CXX :=
FBNEO_DEFINES :=

include $(LOCAL_PATH)/../Makefile.common
include $(LOCAL_PATH)/../Makefile.all

COMMON_FLAGS := -DUSE_SPEEDHACKS -D__LIBRETRO__ -DANDROID -Wno-write-strings -DLSB_FIRST $(FBNEO_DEFINES)

# The release flags src/burner/libretro/Makefile gives every non-MSVC platform:
# -O3 -DNDEBUG -fomit-frame-pointer, and FASTMATH (on by default there) with the
# -frounding-math it pairs it with for neogeo_run.cpp. This file clears CFLAGS and
# includes only Makefile.common/Makefile.all, so the Android core was built at the
# NDK's own -O2 without any of them; ndk-build puts LOCAL_CFLAGS after its
# defaults, so this -O3 wins.
COMMON_FLAGS += -O3 -DNDEBUG -fomit-frame-pointer -ffast-math -frounding-math

# Build shared library including static C module
include $(CLEAR_VARS)
LOCAL_MODULE       := retro
LOCAL_SRC_FILES    := $(SOURCES_C) $(SOURCES_S) $(SOURCES_CXX)
LOCAL_C_INCLUDES   := $(INCLUDE_DIRS)
LOCAL_CFLAGS       := $(CFLAGS) $(COMMON_FLAGS)
LOCAL_CPPFLAGS     := $(CXXFLAGS) $(COMMON_FLAGS)
LOCAL_LDFLAGS      := -Wl,-version-script=$(MAIN_FBNEO_DIR)/burner/libretro/link.T,-z,max-page-size=16384
LOCAL_LDLIBS       := $(LDFLAGS)
LOCAL_CPP_FEATURES := exceptions rtti
LOCAL_DISABLE_FORMAT_STRING_CHECKS := true
LOCAL_SHORT_COMMANDS := true
LOCAL_ARM_MODE := arm

ifeq ($(TARGET_ARCH_ABI),armeabi-v7a)
  LOCAL_ARM_MODE := arm
  LOCAL_ARM_NEON := true
endif

include $(BUILD_SHARED_LIBRARY)
