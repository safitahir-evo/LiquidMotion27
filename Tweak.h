#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

#if __has_include(<roothide.h>)
#import <roothide.h>
#define LM27_PATH(path) jbroot(path)
#else
#define LM27_PATH(path) (path)
#endif

static NSString *const kLM27Domain = @"com.local.liquidmotion27";
static NSString *const kLM27PrefsChangedNotification = @"com.local.liquidmotion27/prefs";

typedef NS_ENUM(NSInteger, LM27Preset) {
    LM27PresetLiquid = 0,   // Balanced iPadOS 27 Liquid feel (default)
    LM27PresetSnappy = 1,   // Faster response tuned for 60Hz A9X
    LM27PresetBouncy = 2,   // Extra fluid overshoot
    LM27PresetCustom = 3,   // User sliders
};

// MARK: - Private iPadOS 16 SpringBoard Interfaces (subset used safely)

@interface SBFFluidBehaviorSettings : NSObject
@property (nonatomic, assign) NSInteger behaviorType;
@property (nonatomic, assign) CGFloat deceleration;
@property (nonatomic, assign) CGFloat dampingRatio;
@property (nonatomic, assign) CGFloat response;
@property (nonatomic, assign) CGFloat retargetImpulse;
@property (nonatomic, assign) CGFloat trackingDampingRatio;
@property (nonatomic, assign) CGFloat trackingResponse;
@property (nonatomic, assign) CGFloat trackingRetargetImpulse;
@property (nonatomic, assign) CGFloat dampingRatioSmoothing;
@property (nonatomic, assign) CGFloat responseSmoothing;
@property (nonatomic, assign) CGFloat trackingDampingRatioSmoothing;
@property (nonatomic, assign) CGFloat trackingResponseSmoothing;
@property (nonatomic, copy) NSString *name;
- (void)setDefaultValues;
@end

@interface SBFluidSwitcherAnimationSettings : NSObject
@property (nonatomic, strong) SBFFluidBehaviorSettings *layoutSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *zoomUpSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *dosidoSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *opacitySettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *cornerRadiusSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *appToHomeSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *homeScreenScaleSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *wallpaperScaleSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *backdropBlurSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *dimmingAlphaSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *floatingDockSettings;
@property (nonatomic, strong) SBFFluidBehaviorSettings *crossblurDosidoSettings;

@property (nonatomic, assign) CGFloat homeScreenScaleInApplication;
@property (nonatomic, assign) CGFloat homeScreenScaleInSwitcher;
@property (nonatomic, assign) CGFloat homeScreenOpacityInApplication;
@property (nonatomic, assign) CGFloat homeScreenOpacityInSwitcher;
@property (nonatomic, assign) CGFloat homeScreenDimmingAlpha;
@property (nonatomic, assign) CGFloat wallpaperScaleInApplication;
@property (nonatomic, assign) CGFloat wallpaperScaleInSwitcher;
@property (nonatomic, assign) CGFloat homeScreenBlurInApplication;
@property (nonatomic, assign) CGFloat homeScreenBlurInSwitcher;
@property (nonatomic, assign) CGFloat crossblurDosidoSmallScale;
@property (nonatomic, assign) CGFloat crossblurDosidoCenterZoomUpScale;
@property (nonatomic, assign) CGFloat floatingDockScaleInSwitcher;
- (void)setDefaultValues;
@end

@interface SBAppSwitcherSettings : NSObject
@property (nonatomic, strong) SBFluidSwitcherAnimationSettings *animationSettings;
- (void)setDefaultValues;
@end

@interface SBAppSwitcherDomain : NSObject
+ (SBAppSwitcherSettings *)rootSettings;
@end

@interface SBHIconZoomSettings : NSObject
@property (nonatomic, strong) SBFFluidBehaviorSettings *centralAnimationSettings;
@property (nonatomic, assign) BOOL labelAlphaWithZoom;
@end

@interface SBHFolderSettings : NSObject
@property (nonatomic, assign) BOOL allowNestedFolders;
@property (nonatomic, assign) CGFloat minPinchScale;
@end

@interface SBHRootFolderSettings : NSObject
@end

@interface SBHomeScreenBackdropViewBase : UIView
@end
