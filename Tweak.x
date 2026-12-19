#import "Tweak.h"

// MARK: - Preferences State

static BOOL gEnabled = YES;
static LM27Preset gPreset = LM27PresetLiquid;
static BOOL gRespectReduceMotion = YES;
static BOOL gEnableWallpaperZoom = YES;
static BOOL gEnableHomeDepth = YES;
static BOOL gEnableBackdropDimBlur = YES;
static BOOL gEnableFolderSpring = YES;

// Custom / resolved animation parameters
static CGFloat gOpenResponse = 0.39;
static CGFloat gOpenDamping = 0.86;
static CGFloat gCloseResponse = 0.42;
static CGFloat gCloseDamping = 0.89;
static CGFloat gSwitcherResponse = 0.35;
static CGFloat gSwitcherDamping = 0.88;
static CGFloat gHomeScaleInApp = 0.89;
static CGFloat gWallpaperScaleInApp = 1.11;
static CGFloat gHomeBlurInApp = 0.85;
static CGFloat gDimmingAlphaInApp = 0.30;
static CGFloat gRetargetImpulse = 0.012;

static NSMutableDictionary *LM27ReadPrefsDict(void) {
    NSString *prefsPath = LM27_PATH(@"/var/mobile/Library/Preferences/com.local.liquidmotion27.plist");
    NSDictionary *dict = [NSDictionary dictionaryWithContentsOfFile:prefsPath];
    if (dict) {
        return [dict mutableCopy];
    }
    return [NSMutableDictionary dictionary];
}

static BOOL LM27Bool(NSDictionary *prefs, NSString *key, BOOL fallback) {
    id val = prefs[key];
    return val ? [val boolValue] : fallback;
}

static CGFloat LM27Float(NSDictionary *prefs, NSString *key, CGFloat fallback, CGFloat minVal, CGFloat maxVal) {
    id val = prefs[key];
    CGFloat f = val ? (CGFloat)[val doubleValue] : fallback;
    if (f < minVal) f = minVal;
    if (f > maxVal) f = maxVal;
    return f;
}

static void LM27LoadPreferences(void) {
    NSDictionary *prefs = LM27ReadPrefsDict();

    gEnabled = LM27Bool(prefs, @"enabled", YES);
    gPreset = (LM27Preset)(prefs[@"preset"] ? [prefs[@"preset"] integerValue] : LM27PresetLiquid);
    gRespectReduceMotion = LM27Bool(prefs, @"respectReduceMotion", YES);
    gEnableWallpaperZoom = LM27Bool(prefs, @"enableWallpaperZoom", YES);
    gEnableHomeDepth = LM27Bool(prefs, @"enableHomeDepth", YES);
    gEnableBackdropDimBlur = LM27Bool(prefs, @"enableBackdropDimBlur", YES);
    gEnableFolderSpring = LM27Bool(prefs, @"enableFolderSpring", YES);

    switch (gPreset) {
        case LM27PresetSnappy:
            gOpenResponse = 0.31;
            gOpenDamping = 0.90;
            gCloseResponse = 0.33;
            gCloseDamping = 0.92;
            gSwitcherResponse = 0.28;
            gSwitcherDamping = 0.91;
            gHomeScaleInApp = 0.92;
            gWallpaperScaleInApp = 1.09;
            gHomeBlurInApp = 0.65;
            gDimmingAlphaInApp = 0.26;
            gRetargetImpulse = 0.008;
            break;

        case LM27PresetBouncy:
            gOpenResponse = 0.44;
            gOpenDamping = 0.78;
            gCloseResponse = 0.47;
            gCloseDamping = 0.81;
            gSwitcherResponse = 0.38;
            gSwitcherDamping = 0.82;
            gHomeScaleInApp = 0.86;
            gWallpaperScaleInApp = 1.14;
            gHomeBlurInApp = 0.95;
            gDimmingAlphaInApp = 0.34;
            gRetargetImpulse = 0.020;
            break;

        case LM27PresetCustom:
            gOpenResponse = LM27Float(prefs, @"openResponse", 0.39, 0.18, 0.75);
            gOpenDamping = LM27Float(prefs, @"openDamping", 0.86, 0.60, 1.05);
            gCloseResponse = LM27Float(prefs, @"closeResponse", 0.42, 0.18, 0.75);
            gCloseDamping = LM27Float(prefs, @"closeDamping", 0.89, 0.60, 1.05);
            gSwitcherResponse = LM27Float(prefs, @"switcherResponse", 0.35, 0.18, 0.70);
            gSwitcherDamping = LM27Float(prefs, @"switcherDamping", 0.88, 0.60, 1.05);
            gHomeScaleInApp = LM27Float(prefs, @"homeScaleInApp", 0.89, 0.78, 1.00);
            gWallpaperScaleInApp = LM27Float(prefs, @"wallpaperScaleInApp", 1.11, 1.00, 1.25);
            gHomeBlurInApp = LM27Float(prefs, @"homeBlurInApp", 0.85, 0.00, 1.20);
            gDimmingAlphaInApp = LM27Float(prefs, @"dimmingAlphaInApp", 0.30, 0.00, 0.60);
            gRetargetImpulse = LM27Float(prefs, @"retargetImpulse", 0.012, 0.0, 0.035);
            break;

        case LM27PresetLiquid:
        default:
            // Tuned to mirror the fluid iPadOS 27 Liquid open + smooth wallpaper zoom-out close
            // while remaining buttery on iPad Pro 9.7 (A9X, 60Hz)
            gOpenResponse = 0.39;
            gOpenDamping = 0.86;
            gCloseResponse = 0.42;
            gCloseDamping = 0.89;
            gSwitcherResponse = 0.35;
            gSwitcherDamping = 0.88;
            gHomeScaleInApp = 0.89;
            gWallpaperScaleInApp = 1.11;
            gHomeBlurInApp = 0.85;
            gDimmingAlphaInApp = 0.30;
            gRetargetImpulse = 0.012;
            break;
    }
}

static BOOL LM27ShouldApply(void) {
    if (!gEnabled) return NO;
    if (gRespectReduceMotion && UIAccessibilityIsReduceMotionEnabled()) return NO;
    return YES;
}

// MARK: - Safe Private Property Helpers

static void LM27SafeSetDouble(id obj, NSString *key, CGFloat value) {
    if (!obj || !key) return;
    @try {
        [obj setValue:@(value) forKey:key];
    } @catch (__unused NSException *e) {
        // Property renamed or unavailable on this iPadOS build; skip safely.
    }
}

static id LM27SafeGetObject(id obj, NSString *key) {
    if (!obj || !key) return nil;
    @try {
        return [obj valueForKey:key];
    } @catch (__unused NSException *e) {
        return nil;
    }
}

static void LM27ApplyFluidSpring(id settings,
                                 CGFloat response,
                                 CGFloat dampingRatio,
                                 CGFloat trackingResponse,
                                 CGFloat trackingDamping,
                                 CGFloat retargetImpulse) {
    if (!settings) return;
    LM27SafeSetDouble(settings, @"dampingRatio", dampingRatio);
    LM27SafeSetDouble(settings, @"response", response);
    LM27SafeSetDouble(settings, @"retargetImpulse", retargetImpulse);
    LM27SafeSetDouble(settings, @"trackingDampingRatio", trackingDamping);
    LM27SafeSetDouble(settings, @"trackingResponse", trackingResponse);
    LM27SafeSetDouble(settings, @"trackingRetargetImpulse", retargetImpulse * 0.5);
    LM27SafeSetDouble(settings, @"dampingRatioSmoothing", 0.0);
    LM27SafeSetDouble(settings, @"responseSmoothing", 0.0);
}

static void LM27ApplySwitcherAnimationSettings(id animSettings) {
    if (!animSettings || !LM27ShouldApply()) return;

    // 1. App Opening (Zoom Up from icon/dock)
    id zoomUp = LM27SafeGetObject(animSettings, @"zoomUpSettings");
    LM27ApplyFluidSpring(zoomUp, gOpenResponse, gOpenDamping, 0.14, 0.90, gRetargetImpulse);

    // 2. App Closing (Swipe home / minimize back to icon or dock)
    id appToHome = LM27SafeGetObject(animSettings, @"appToHomeSettings");
    LM27ApplyFluidSpring(appToHome, gCloseResponse, gCloseDamping, 0.15, 0.92, gRetargetImpulse * 0.85);

    // 3. Layout & Switcher cards
    id layout = LM27SafeGetObject(animSettings, @"layoutSettings");
    LM27ApplyFluidSpring(layout, gSwitcherResponse, gSwitcherDamping, 0.10, 0.90, gRetargetImpulse * 0.7);

    // 4. App-to-app / multitasking card transitions
    id dosido = LM27SafeGetObject(animSettings, @"dosidoSettings");
    LM27ApplyFluidSpring(dosido, gSwitcherResponse + 0.02, gSwitcherDamping + 0.01, 0.12, 0.90, gRetargetImpulse * 0.6);

    id crossblurDosido = LM27SafeGetObject(animSettings, @"crossblurDosidoSettings");
    LM27ApplyFluidSpring(crossblurDosido, gSwitcherResponse + 0.02, gSwitcherDamping + 0.01, 0.12, 0.90, gRetargetImpulse * 0.5);

    // 5. Floating dock elasticity
    id floatingDock = LM27SafeGetObject(animSettings, @"floatingDockSettings");
    LM27ApplyFluidSpring(floatingDock, gCloseResponse - 0.03, gCloseDamping - 0.02, 0.10, 0.90, gRetargetImpulse);

    // 6. Opacity & Corner Radius morph smoothness
    id opacity = LM27SafeGetObject(animSettings, @"opacitySettings");
    LM27ApplyFluidSpring(opacity, gCloseResponse * 0.72, 0.96, 0.08, 0.98, 0.0);

    id cornerRadius = LM27SafeGetObject(animSettings, @"cornerRadiusSettings");
    LM27ApplyFluidSpring(cornerRadius, gCloseResponse * 0.85, 0.94, 0.10, 0.96, 0.0);

    // 7. Home Screen Depth Scale (parallax recede on open, settle back on close)
    if (gEnableHomeDepth) {
        CGFloat switcherHomeScale = 1.0 - ((1.0 - gHomeScaleInApp) * 0.48);
        LM27SafeSetDouble(animSettings, @"homeScreenScaleInApplication", gHomeScaleInApp);
        LM27SafeSetDouble(animSettings, @"homeScreenScaleInSwitcher", switcherHomeScale);
        LM27SafeSetDouble(animSettings, @"floatingDockScaleInSwitcher", 0.965);
        LM27SafeSetDouble(animSettings, @"crossblurDosidoSmallScale", 0.945);
        LM27SafeSetDouble(animSettings, @"crossblurDosidoCenterZoomUpScale", 1.03);

        id homeScaleSpring = LM27SafeGetObject(animSettings, @"homeScreenScaleSettings");
        LM27ApplyFluidSpring(homeScaleSpring, gCloseResponse + 0.03, gCloseDamping + 0.02, 0.12, 0.92, gRetargetImpulse * 0.4);
    }

    // 8. Smooth Wallpaper Zoom-Out on Close / Zoom-In on Open
    if (gEnableWallpaperZoom) {
        CGFloat switcherWallScale = 1.0 + ((gWallpaperScaleInApp - 1.0) * 0.55);
        LM27SafeSetDouble(animSettings, @"wallpaperScaleInApplication", gWallpaperScaleInApp);
        LM27SafeSetDouble(animSettings, @"wallpaperScaleInSwitcher", switcherWallScale);

        id wallScaleSpring = LM27SafeGetObject(animSettings, @"wallpaperScaleSettings");
        LM27ApplyFluidSpring(wallScaleSpring, gCloseResponse + 0.04, 0.92, 0.14, 0.94, 0.0);
    }

    // 9. Liquid Glass Backdrop Blur & Dimming Ramp
    if (gEnableBackdropDimBlur) {
        LM27SafeSetDouble(animSettings, @"homeScreenBlurInApplication", gHomeBlurInApp);
        LM27SafeSetDouble(animSettings, @"homeScreenBlurInSwitcher", gHomeBlurInApp * 0.72);
        LM27SafeSetDouble(animSettings, @"homeScreenDimmingAlpha", gDimmingAlphaInApp);

        id blurSpring = LM27SafeGetObject(animSettings, @"backdropBlurSettings");
        LM27ApplyFluidSpring(blurSpring, gCloseResponse * 0.92, 0.95, 0.10, 0.96, 0.0);

        id dimSpring = LM27SafeGetObject(animSettings, @"dimmingAlphaSettings");
        LM27ApplyFluidSpring(dimSpring, gCloseResponse * 0.85, 0.96, 0.09, 0.98, 0.0);
    }
}

static void LM27ApplyLiveToDomain(void) {
    Class domainCls = NSClassFromString(@"SBAppSwitcherDomain");
    if (!domainCls || ![domainCls respondsToSelector:@selector(rootSettings)]) return;

    id rootSettings = [domainCls rootSettings];
    if (!rootSettings) return;

    if ([rootSettings respondsToSelector:@selector(setDefaultValues)]) {
        [rootSettings setDefaultValues];
    }

    id animSettings = LM27SafeGetObject(rootSettings, @"animationSettings");
    if (animSettings) {
        LM27ApplySwitcherAnimationSettings(animSettings);
    }
}

static void LM27PrefsChangedCallback(CFNotificationCenterRef center,
                                     void *observer,
                                     CFStringRef name,
                                     const void *object,
                                     CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{
        LM27LoadPreferences();
        LM27ApplyLiveToDomain();
    });
}

// MARK: - SpringBoard Hooks

%hook SBFluidSwitcherAnimationSettings

- (void)setDefaultValues {
    %orig;
    LM27ApplySwitcherAnimationSettings(self);
}

// Re-apply dynamically when queried in case iPadOS resets individual sub-settings
- (SBFFluidBehaviorSettings *)zoomUpSettings {
    SBFFluidBehaviorSettings *settings = %orig;
    if (settings && LM27ShouldApply()) {
        LM27ApplyFluidSpring(settings, gOpenResponse, gOpenDamping, 0.14, 0.90, gRetargetImpulse);
    }
    return settings;
}

- (SBFFluidBehaviorSettings *)appToHomeSettings {
    SBFFluidBehaviorSettings *settings = %orig;
    if (settings && LM27ShouldApply()) {
        LM27ApplyFluidSpring(settings, gCloseResponse, gCloseDamping, 0.15, 0.92, gRetargetImpulse * 0.85);
    }
    return settings;
}

- (SBFFluidBehaviorSettings *)wallpaperScaleSettings {
    SBFFluidBehaviorSettings *settings = %orig;
    if (settings && LM27ShouldApply() && gEnableWallpaperZoom) {
        LM27ApplyFluidSpring(settings, gCloseResponse + 0.04, 0.92, 0.14, 0.94, 0.0);
    }
    return settings;
}

- (SBFFluidBehaviorSettings *)homeScreenScaleSettings {
    SBFFluidBehaviorSettings *settings = %orig;
    if (settings && LM27ShouldApply() && gEnableHomeDepth) {
        LM27ApplyFluidSpring(settings, gCloseResponse + 0.03, gCloseDamping + 0.02, 0.12, 0.92, gRetargetImpulse * 0.4);
    }
    return settings;
}

- (CGFloat)homeScreenScaleInApplication {
    return (LM27ShouldApply() && gEnableHomeDepth) ? gHomeScaleInApp : %orig;
}

- (CGFloat)homeScreenScaleInSwitcher {
    if (LM27ShouldApply() && gEnableHomeDepth) {
        return 1.0 - ((1.0 - gHomeScaleInApp) * 0.48);
    }
    return %orig;
}

- (CGFloat)wallpaperScaleInApplication {
    return (LM27ShouldApply() && gEnableWallpaperZoom) ? gWallpaperScaleInApp : %orig;
}

- (CGFloat)wallpaperScaleInSwitcher {
    if (LM27ShouldApply() && gEnableWallpaperZoom) {
        return 1.0 + ((gWallpaperScaleInApp - 1.0) * 0.55);
    }
    return %orig;
}

- (CGFloat)homeScreenDimmingAlpha {
    return (LM27ShouldApply() && gEnableBackdropDimBlur) ? gDimmingAlphaInApp : %orig;
}

%end

// Smooth folder open/close spring to match app animations
%hook SBHIconZoomSettings

- (void)setDefaultValues {
    %orig;
    if (!LM27ShouldApply() || !gEnableFolderSpring) return;
    id central = LM27SafeGetObject(self, @"centralAnimationSettings");
    LM27ApplyFluidSpring(central, gOpenResponse * 0.95, gOpenDamping, 0.12, 0.90, gRetargetImpulse * 0.6);
}

%end

// Ensure fluid app icon zoom label fade stays crisp during open/close
%hook SBHIconAnimationSettings

- (void)setDefaultValues {
    %orig;
    if (!LM27ShouldApply() || !gEnableFolderSpring) return;
    id central = LM27SafeGetObject(self, @"centralAnimationSettings");
    if (central) {
        LM27ApplyFluidSpring(central, gOpenResponse * 0.92, gOpenDamping + 0.01, 0.11, 0.90, gRetargetImpulse * 0.5);
    }
}

%end

// MARK: - Constructor

%ctor {
    LM27LoadPreferences();
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        LM27PrefsChangedCallback,
        (__bridge CFStringRef)kLM27PrefsChangedNotification,
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );
    %init;
}
