#import "LM27RootListController.h"
#import <spawn.h>

#if __has_include(<roothide.h>)
#import <roothide.h>
#define LM27_PATH(path) jbroot(path)
#else
#define LM27_PATH(path) (path)
#endif

static NSString *const kLM27PrefsChangedNotification = @"com.local.liquidmotion27/prefs";

extern char **environ;

static NSString *LM27PrefsFilePath(void) {
    return LM27_PATH(@"/var/mobile/Library/Preferences/com.local.liquidmotion27.plist");
}

@implementation LM27RootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    UIBarButtonItem *respringButton = [[UIBarButtonItem alloc] initWithTitle:@"Respring"
                                                                       style:UIBarButtonItemStylePlain
                                                                      target:self
                                                                      action:@selector(applyAndRespring)];
    self.navigationItem.rightBarButtonItem = respringButton;
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:LM27PrefsFilePath()];
    NSString *key = specifier.properties[@"key"];
    if (!key) return [super readPreferenceValue:specifier];
    return prefs[key] ?: specifier.properties[@"default"];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *path = LM27PrefsFilePath();
    NSMutableDictionary *prefs = [[NSDictionary dictionaryWithContentsOfFile:path] mutableCopy] ?: [NSMutableDictionary dictionary];
    NSString *key = specifier.properties[@"key"];
    if (key && value) {
        prefs[key] = value;
        [prefs writeToFile:path atomically:YES];
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            (__bridge CFStringRef)kLM27PrefsChangedNotification,
            NULL,
            NULL,
            YES
        );
    }
}

- (void)applyAndRespring {
    pid_t pid;
    NSString *sbreloadPath = LM27_PATH(@"/usr/bin/sbreload");
    const char *args[] = { sbreloadPath.UTF8String, NULL };
    int status = posix_spawn(&pid, sbreloadPath.UTF8String, NULL, NULL, (char *const *)args, environ);
    if (status != 0) {
        NSString *killallPath = LM27_PATH(@"/usr/bin/killall");
        const char *fallbackArgs[] = { killallPath.UTF8String, "-9", "SpringBoard", NULL };
        posix_spawn(&pid, killallPath.UTF8String, NULL, NULL, (char *const *)fallbackArgs, environ);
    }
}

- (void)resetDefaults {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Reset LiquidMotion27?"
                                                                   message:@"This restores all animation settings to the default iPadOS 27 Liquid preset."
                                                            preferredStyle:UIAlertControllerStyleAlert];

    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Reset" style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *action) {
        [[NSFileManager defaultManager] removeItemAtPath:LM27PrefsFilePath() error:nil];
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            (__bridge CFStringRef)kLM27PrefsChangedNotification,
            NULL,
            NULL,
            YES
        );
        [self reloadSpecifiers];
    }]];

    [self presentViewController:alert animated:YES completion:nil];
}

@end
