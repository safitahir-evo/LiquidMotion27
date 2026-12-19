TARGET := iphone:clang:latest:16.0
ARCHS = arm64
THEOS_PACKAGE_SCHEME = roothide

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = LiquidMotion27Prefs

LiquidMotion27Prefs_FILES = LM27RootListController.m
LiquidMotion27Prefs_FRAMEWORKS = UIKit Foundation
LiquidMotion27Prefs_PRIVATE_FRAMEWORKS = Preferences
LiquidMotion27Prefs_INSTALL_PATH = /Library/PreferenceBundles
LiquidMotion27Prefs_CFLAGS = -fobjc-arc -Wall -Wno-deprecated-declarations

include $(THEOS_MAKE_PATH)/bundle.mk

internal-stage::
	$(ECHO_NOTHING)mkdir -p $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/LiquidMotion27Prefs.plist$(ECHO_END)
