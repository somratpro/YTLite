TARGET := iphone:clang:16.5:15.0
ARCHS = arm64
DEBUG = 0
FINALPACKAGE = 1
INSTALL_TARGET_PROCESSES = YouTube

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = PlainTube
$(TWEAK_NAME)_FILES = Sideload.x Background.x Ads.x PiP.x SponsorSkip.x TabBar.x Settings.x PTPrefs.m PTSponsorClient.m PTSkipTracker.m
$(TWEAK_NAME)_CFLAGS = -fobjc-arc
$(TWEAK_NAME)_FRAMEWORKS = UIKit Foundation AVKit AVFoundation Security

include $(THEOS_MAKE_PATH)/tweak.mk
