TARGET := iphone:clang:latest:16.0
ARCHS = arm64
THEOS_PACKAGE_SCHEME = roothide
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LiquidMotion27

LiquidMotion27_FILES = Tweak.x
LiquidMotion27_CFLAGS = -fobjc-arc -Wall -Wno-unused-function -Wno-deprecated-declarations
LiquidMotion27_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += liquidmotion27prefs
include $(THEOS_MAKE_PATH)/aggregate.mk

before-all::
	rm -rf ./packages
