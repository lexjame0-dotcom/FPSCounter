#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@interface FPSMonitor : NSObject
@property (nonatomic, strong) CADisplayLink *link;
@property (nonatomic, strong) UIWindow *window;
@property (nonatomic, strong) UILabel *label;
@property (nonatomic) CFTimeInterval lastTime;
@property (nonatomic) NSUInteger frames;
@end

@implementation FPSMonitor

- (void)setupWindow {
    UIWindowScene *scene = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes) {
        if ([s isKindOfClass:UIWindowScene.class] &&
            s.activationState == UISceneActivationStateForegroundActive) {
            scene = (UIWindowScene *)s;
            break;
        }
    }
    if (!scene) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1 * NSEC_PER_SEC),
                       dispatch_get_main_queue(), ^{ [self setupWindow]; });
        return;
    }

    self.window = [[UIWindow alloc] initWithWindowScene:scene];
    self.window.frame = CGRectMake(10, 50, 90, 28);
    self.window.windowLevel = UIWindowLevelAlert + 100;
    self.window.userInteractionEnabled = NO;
    self.window.backgroundColor = UIColor.clearColor;
    self.window.rootViewController = [UIViewController new];

    self.label = [[UILabel alloc] initWithFrame:self.window.bounds];
    self.label.backgroundColor = [UIColor colorWithWhite:0 alpha:0.6];
    self.label.textColor = UIColor.greenColor;
    self.label.textAlignment = NSTextAlignmentCenter;
    self.label.font = [UIFont monospacedDigitSystemFontOfSize:14 weight:UIFontWeightBold];
    self.label.layer.cornerRadius = 8;
    self.label.clipsToBounds = YES;
    self.label.text = @"-- FPS";
    [self.window.rootViewController.view addSubview:self.label];
    self.window.hidden = NO;

    self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
    [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
}

- (void)tick:(CADisplayLink *)link {
    if (self.lastTime == 0) { self.lastTime = link.timestamp; return; }
    self.frames++;
    CFTimeInterval delta = link.timestamp - self.lastTime;
    if (delta >= 1.0) {
        int fps = (int)round(self.frames / delta);
        self.label.text = [NSString stringWithFormat:@"%d FPS", fps];
        self.label.textColor = fps >= 50 ? UIColor.greenColor
                             : fps >= 30 ? UIColor.yellowColor : UIColor.redColor;
        self.frames = 0;
        self.lastTime = link.timestamp;
    }
}
@end

static FPSMonitor *monitor;

__attribute__((constructor))
static void init(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        monitor = [FPSMonitor new];
        [monitor setupWindow];
    });
}
