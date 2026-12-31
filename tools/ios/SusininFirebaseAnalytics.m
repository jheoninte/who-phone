#import <Foundation/Foundation.h>
#import <FirebaseCore/FirebaseCore.h>
#import <FirebaseAnalytics/FirebaseAnalytics.h>

@interface SusininFirebaseAnalytics : NSObject
+ (BOOL)configure;
+ (void)logEvent:(NSString *)event json:(NSString *)json;
@end

@implementation SusininFirebaseAnalytics
+ (BOOL)configure {
    __block BOOL ready = NO;
    void (^setup)(void) = ^{
        NSURL *config = [NSBundle.mainBundle URLForResource:@"GoogleService-Info" withExtension:@"plist"];
        if (config == nil) {
            return;
        }
        if (FIRApp.defaultApp == nil) {
            [FIRApp configure];
        }
        ready = FIRApp.defaultApp != nil;
    };
    if (NSThread.isMainThread) {
        setup();
    } else {
        dispatch_sync(dispatch_get_main_queue(), setup);
    }
    return ready;
}

+ (void)logEvent:(NSString *)event json:(NSString *)json {
    if (FIRApp.defaultApp == nil || event.length == 0 || json == nil) {
        return;
    }
    NSData *data = [json dataUsingEncoding:NSUTF8StringEncoding];
    id params = [NSJSONSerialization JSONObjectWithData:data options:0 error:NULL];
    if ([params isKindOfClass:NSDictionary.class]) {
        [FIRAnalytics logEventWithName:event parameters:params];
    }
}
@end
