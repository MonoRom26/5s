#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

@interface SBIconView : UIView
@end

@interface SBIconListView : UIView
- (NSArray *)icons;
- (SBIconView *)viewForIcon:(id)icon;
@end

static const void *kWheelAngleKey = &kWheelAngleKey;
static const void *kWheelVelocityKey = &kWheelVelocityKey;
static const void *kDisplayLinkKey = &kDisplayLinkKey;
static const void *kLastTimestampKey = &kLastTimestampKey;
static const void *kGestureAddedKey = &kGestureAddedKey;
static const void *kClockViewKey = &kClockViewKey;
static const void *kModeControlKey = &kModeControlKey;
static const void *kClockPageKey = &kClockPageKey;
static const void *kWatchPageKey = &kWatchPageKey;
static const void *kTimeLabelKey = &kTimeLabelKey;
static const void *kDateLabelKey = &kDateLabelKey;
static const void *kBatteryLabelKey = &kBatteryLabelKey;
static const void *kWatchLabelKey = &kWatchLabelKey;
static const void *kStartStopBtnKey = &kStartStopBtnKey;
static const void *kResetBtnKey = &kResetBtnKey;
static const void *kClockTimerKey = &kClockTimerKey;
static const void *kWatchDisplayLinkKey = &kWatchDisplayLinkKey;
static const void *kWatchRunningKey = &kWatchRunningKey;
static const void *kWatchStartTimeKey = &kWatchStartTimeKey;
static const void *kWatchAccumulatedKey = &kWatchAccumulatedKey;
static const void *kAutoSpinTimerKey = &kAutoSpinTimerKey;
static const void *kAutoSpinningKey = &kAutoSpinningKey;
static const void *kNeonGradOuterKey = &kNeonGradOuterKey;
static const void *kNeonGradCoreKey = &kNeonGradCoreKey;
static const void *kNeonHueKey = &kNeonHueKey;
static const void *kNeonDisplayLinkKey = &kNeonDisplayLinkKey;
static const void *kNeonLastTimestampKey = &kNeonLastTimestampKey;
static const void *kCachedIconViewsKey = &kCachedIconViewsKey;
static const void *kInitialScheduledKey = &kInitialScheduledKey;

@interface SBIconListView (RadialWheel) <UIGestureRecognizerDelegate>
- (BOOL)rr_isDock;
- (BOOL)rr_isPageVisible;
- (CGFloat)rr_angle;
- (void)rr_setAngle:(CGFloat)angle;
- (CGFloat)rr_velocity;
- (void)rr_setVelocity:(CGFloat)velocity;
- (BOOL)rr_isAutoSpinning;
- (void)rr_setAutoSpinning:(BOOL)spinning;
- (void)rr_refreshIconViewsCache;
- (void)rr_scheduleInitialLayouts;
- (void)rr_onPageBecameVisible;
- (void)rr_layoutRadialIcons;
- (void)rr_setupWheelIfNeeded;
- (void)rr_setupCenterCardIfNeeded;
- (void)rr_setupFullFrameRainbowBorderOnView:(UIView *)card;
- (void)rr_startNeonLoopIfNeeded;
- (void)rr_stopNeonLoop;
- (void)rr_stepNeonAt60FPS:(CADisplayLink *)link;
- (void)rr_modeChanged:(UISegmentedControl *)sender;
- (void)rr_updateClockAndBatteryText;
- (void)rr_toggleStopwatch;
- (void)rr_resetStopwatch;
- (void)rr_updateStopwatchDisplay:(CADisplayLink *)link;
- (void)rr_stopAllSpinning;
- (void)rr_scheduleAutoSpinAfterDelay;
- (void)rr_startAutoSpin;
- (void)rr_ensureDisplayLinkRunning;
- (void)rr_handlePan:(UIPanGestureRecognizer *)gesture;
- (void)rr_stepAnimation:(CADisplayLink *)link;
- (UIScrollView *)rr_parentScrollView;
@end

%hook SBIconListView

- (void)layoutSubviews {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_scheduleInitialLayouts];
}

- (void)layoutIconsNow {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_scheduleInitialLayouts];
}

- (void)layoutIconsIfNeeded {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_scheduleInitialLayouts];
}

- (void)layoutIconsIfNeeded:(double)arg1 animationType:(long long)arg2 options:(unsigned long long)arg3 {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_scheduleInitialLayouts];
}

- (void)layoutIconsIfNeeded:(double)arg1 domino:(BOOL)arg2 {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_scheduleInitialLayouts];
}

- (void)didAddSubview:(UIView *)subview {
    %orig;
    if ([self rr_isDock]) return;
    if ([subview isKindOfClass:objc_getClass("SBIconView")]) {
        [self rr_refreshIconViewsCache];
        [self rr_layoutRadialIcons];
    }
}

- (void)willRemoveSubview:(UIView *)subview {
    %orig;
    if ([self rr_isDock]) return;
    if ([subview isKindOfClass:objc_getClass("SBIconView")]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (![self rr_isDock]) {
                [self rr_refreshIconViewsCache];
                [self rr_layoutRadialIcons];
            }
        });
    }
}

- (void)didMoveToWindow {
    %orig;
    if ([self rr_isDock]) return;
    if (self.window) {
        [self rr_refreshIconViewsCache];
        [self rr_setupWheelIfNeeded];
        [self rr_setupCenterCardIfNeeded];
        [self rr_layoutRadialIcons];
        [self rr_scheduleInitialLayouts];
    } else {
        [self rr_stopAllSpinning];
        [self rr_stopNeonLoop];
    }
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    if (![self rr_isDock] && [self rr_isPageVisible]) {
        [self rr_stopAllSpinning];
    }
    %orig;
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    %orig;
    if (![self rr_isDock] && [self rr_isPageVisible]) {
        [self rr_scheduleAutoSpinAfterDelay];
    }
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    %orig;
    if (![self rr_isDock] && [self rr_isPageVisible]) {
        [self rr_scheduleAutoSpinAfterDelay];
    }
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];

    NSTimer *clockTimer = objc_getAssociatedObject(self, kClockTimerKey);
    if (clockTimer) [clockTimer invalidate];

    NSTimer *idleTimer = objc_getAssociatedObject(self, kAutoSpinTimerKey);
    if (idleTimer) [idleTimer invalidate];

    CADisplayLink *link = objc_getAssociatedObject(self, kDisplayLinkKey);
    if (link) [link invalidate];

    CADisplayLink *watchLink = objc_getAssociatedObject(self, kWatchDisplayLinkKey);
    if (watchLink) [watchLink invalidate];

    CADisplayLink *neonLink = objc_getAssociatedObject(self, kNeonDisplayLinkKey);
    if (neonLink) [neonLink invalidate];

    %orig;
}

%new
- (BOOL)rr_isDock {
    Class dockClass = objc_getClass("SBDockIconListView");
    if (dockClass && [self isKindOfClass:dockClass]) {
        return YES;
    }
    Class floatingDockClass = objc_getClass("SBFloatingDockIconListView");
    if (floatingDockClass && [self isKindOfClass:floatingDockClass]) {
        return YES;
    }
    NSString *clsName = NSStringFromClass([self class]);
    if ([clsName rangeOfString:@"Dock"].location != NSNotFound) {
        return YES;
    }
    if ([self respondsToSelector:@selector(iconLocation)]) {
        id loc = [self performSelector:@selector(iconLocation)];
        if ([loc isKindOfClass:[NSString class]] && [(NSString *)loc rangeOfString:@"Dock"].location != NSNotFound) {
            return YES;
        }
    }
    if (self.bounds.size.height > 0 && self.bounds.size.height < 145.0) {
        return YES;
    }
    return NO;
}

%new
- (BOOL)rr_isPageVisible {
    if (!self.window || self.hidden || self.alpha < 0.05) return NO;
    UIScrollView *scrollView = [self rr_parentScrollView];
    if (!scrollView) return YES;

    CGRect pageFrameInScroll = [self convertRect:self.bounds toView:scrollView];
    CGRect visibleBounds = scrollView.bounds;
    CGRect intersection = CGRectIntersection(pageFrameInScroll, visibleBounds);
    if (CGRectIsNull(intersection) || intersection.size.width < (self.bounds.size.width * 0.25)) {
        return NO;
    }
    return YES;
}

%new
- (CGFloat)rr_angle {
    NSNumber *val = objc_getAssociatedObject(self, kWheelAngleKey);
    return val ? [val doubleValue] : 0.0;
}

%new
- (void)rr_setAngle:(CGFloat)angle {
    objc_setAssociatedObject(self, kWheelAngleKey, @(angle), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (CGFloat)rr_velocity {
    NSNumber *val = objc_getAssociatedObject(self, kWheelVelocityKey);
    return val ? [val doubleValue] : 0.0;
}

%new
- (void)rr_setVelocity:(CGFloat)velocity {
    objc_setAssociatedObject(self, kWheelVelocityKey, @(velocity), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (BOOL)rr_isAutoSpinning {
    NSNumber *val = objc_getAssociatedObject(self, kAutoSpinningKey);
    return [val boolValue];
}

%new
- (void)rr_setAutoSpinning:(BOOL)spinning {
    objc_setAssociatedObject(self, kAutoSpinningKey, @(spinning), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (UIScrollView *)rr_parentScrollView {
    UIView *parent = self.superview;
    while (parent) {
        if ([parent isKindOfClass:[UIScrollView class]]) {
            return (UIScrollView *)parent;
        }
        parent = parent.superview;
    }
    return nil;
}

%new
- (void)rr_refreshIconViewsCache {
    Class iconViewClass = objc_getClass("SBIconView");
    NSArray *subs = [self.subviews copy];
    NSMutableArray *iconViews = [NSMutableArray arrayWithCapacity:subs.count];
    for (UIView *subview in subs) {
        if ([subview isKindOfClass:iconViewClass] && !subview.hidden) {
            subview.layer.shouldRasterize = YES;
            subview.layer.rasterizationScale = [UIScreen mainScreen].scale;
            [iconViews addObject:subview];
        }
    }
    objc_setAssociatedObject(self, kCachedIconViewsKey, iconViews, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (void)rr_scheduleInitialLayouts {
    if ([objc_getAssociatedObject(self, kInitialScheduledKey) boolValue]) return;
    objc_setAssociatedObject(self, kInitialScheduledKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    double delays[4] = {0.05, 0.25, 0.65, 1.25};
    for (int i = 0; i < 4; i++) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delays[i] * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if ([self rr_isDock]) return;
            [self rr_refreshIconViewsCache];
            [self rr_setupWheelIfNeeded];
            [self rr_setupCenterCardIfNeeded];
            [self rr_layoutRadialIcons];
            if ([self rr_isPageVisible]) {
                [self rr_onPageBecameVisible];
            }
        });
    }
}

%new
- (void)rr_onPageBecameVisible {
    if ([self rr_isDock]) return;
    if (![self rr_isPageVisible]) {
        [self rr_stopAllSpinning];
        [self rr_stopNeonLoop];
        return;
    }

    [self rr_refreshIconViewsCache];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_startNeonLoopIfNeeded];
    [self rr_updateClockAndBatteryText];

    if (![self rr_isAutoSpinning] && fabs([self rr_velocity]) < 0.05) {
        [self rr_scheduleAutoSpinAfterDelay];
    }
}

%new
- (void)rr_setupWheelIfNeeded {
    NSNumber *added = objc_getAssociatedObject(self, kGestureAddedKey);
    if ([added boolValue]) return;
    objc_setAssociatedObject(self, kGestureAddedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(rr_handlePan:)];
    pan.cancelsTouchesInView = NO;
    pan.delegate = self;
    [self addGestureRecognizer:pan];

    [self rr_scheduleAutoSpinAfterDelay];
}

%new
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    if (![gestureRecognizer isKindOfClass:[UIPanGestureRecognizer class]]) return YES;
    if (![self rr_isPageVisible]) return NO;

    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:self];
    CGPoint location = [pan locationInView:self];

    CGPoint center = CGPointMake(self.bounds.size.width * 0.5, self.bounds.size.height * 0.5);
    CGFloat dx = location.x - center.x;
    CGFloat dy = location.y - center.y;
    CGFloat dist = hypot(dx, dy);
    CGFloat ringRadius = MIN(self.bounds.size.width, self.bounds.size.height) * 0.42;

    if (dist > (ringRadius * 0.48)) {
        return YES;
    }

    if (fabs(velocity.x) > fabs(velocity.y) * 1.15) {
        return NO;
    }

    return YES;
}

%new
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return NO;
}

%new
- (void)rr_setupCenterCardIfNeeded {
    UIView *card = objc_getAssociatedObject(self, kClockViewKey);
    if (!card) {
        CGFloat cardW = 166.0;
        CGFloat cardH = 144.0;
        card = [[UIView alloc] initWithFrame:CGRectMake(0, 0, cardW, cardH)];
        card.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.80];
        card.layer.cornerRadius = 18.0;
        card.clipsToBounds = NO;
        card.userInteractionEnabled = YES;

        // Full-frame continuous multi-color RGB spectrum border around entire card
        [self rr_setupFullFrameRainbowBorderOnView:card];

        UISegmentedControl *modeControl = [[UISegmentedControl alloc] initWithItems:@[@"Clock", @"Watch"]];
        modeControl.frame = CGRectMake(10, 8, cardW - 20, 24);
        modeControl.selectedSegmentIndex = 0;
        if ([modeControl respondsToSelector:@selector(setSelectedSegmentTintColor:)]) {
            [modeControl performSelector:@selector(setSelectedSegmentTintColor:) withObject:[UIColor colorWithRed:0.0 green:0.88 blue:1.0 alpha:0.92]];
        } else if ([modeControl respondsToSelector:@selector(setTintColor:)]) {
            modeControl.tintColor = [UIColor colorWithRed:0.0 green:0.88 blue:1.0 alpha:1.0];
        }
        NSDictionary *textAttrs = @{
            NSFontAttributeName: [UIFont boldSystemFontOfSize:11.0],
            NSForegroundColorAttributeName: [UIColor whiteColor]
        };
        [modeControl setTitleTextAttributes:textAttrs forState:UIControlStateNormal];
        [modeControl setTitleTextAttributes:textAttrs forState:UIControlStateSelected];
        [modeControl addTarget:self action:@selector(rr_modeChanged:) forControlEvents:UIControlEventValueChanged];
        [card addSubview:modeControl];

        // Clock Page (Time + Date + Color-coded Battery Status)
        UIView *clockPage = [[UIView alloc] initWithFrame:CGRectMake(0, 36, cardW, cardH - 36)];
        clockPage.backgroundColor = [UIColor clearColor];

        UILabel *timeLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 2, cardW - 8, 42)];
        timeLabel.backgroundColor = [UIColor clearColor];
        timeLabel.textColor = [UIColor whiteColor];
        timeLabel.textAlignment = NSTextAlignmentCenter;
        timeLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:36.0] ?: [UIFont systemFontOfSize:36.0];
        timeLabel.shadowColor = [UIColor colorWithWhite:0.0 alpha:0.7];
        timeLabel.shadowOffset = CGSizeMake(0, 1);

        UILabel *dateLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 46, cardW - 8, 20)];
        dateLabel.backgroundColor = [UIColor clearColor];
        dateLabel.textColor = [UIColor colorWithRed:0.78 green:0.95 blue:1.0 alpha:0.95];
        dateLabel.textAlignment = NSTextAlignmentCenter;
        dateLabel.font = [UIFont fontWithName:@"HelveticaNeue-Medium" size:13.0] ?: [UIFont boldSystemFontOfSize:13.0];

        UILabel *batteryLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 70, cardW - 8, 22)];
        batteryLabel.backgroundColor = [UIColor clearColor];
        batteryLabel.textAlignment = NSTextAlignmentCenter;
        batteryLabel.font = [UIFont boldSystemFontOfSize:13.0];
        batteryLabel.shadowColor = [UIColor colorWithWhite:0.0 alpha:0.75];
        batteryLabel.shadowOffset = CGSizeMake(0, 1);

        [clockPage addSubview:timeLabel];
        [clockPage addSubview:dateLabel];
        [clockPage addSubview:batteryLabel];
        [card addSubview:clockPage];

        // Watch (Stopwatch) Page
        UIView *watchPage = [[UIView alloc] initWithFrame:CGRectMake(0, 36, cardW, cardH - 36)];
        watchPage.backgroundColor = [UIColor clearColor];
        watchPage.hidden = YES;

        UILabel *watchLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 10, cardW - 8, 42)];
        watchLabel.backgroundColor = [UIColor clearColor];
        watchLabel.textColor = [UIColor whiteColor];
        watchLabel.textAlignment = NSTextAlignmentCenter;
        watchLabel.text = @"00:00.00";
        watchLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:30.0] ?: [UIFont systemFontOfSize:30.0];
        watchLabel.adjustsFontSizeToFitWidth = YES;

        UIButton *startStopBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        startStopBtn.frame = CGRectMake(12, 60, 66, 30);
        startStopBtn.backgroundColor = [UIColor colorWithRed:0.16 green:0.72 blue:0.32 alpha:0.95];
        startStopBtn.layer.cornerRadius = 8.0;
        startStopBtn.titleLabel.font = [UIFont boldSystemFontOfSize:12.0];
        [startStopBtn setTitle:@"Start" forState:UIControlStateNormal];
        [startStopBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [startStopBtn addTarget:self action:@selector(rr_toggleStopwatch) forControlEvents:UIControlEventTouchUpInside];

        UIButton *resetBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        resetBtn.frame = CGRectMake(cardW - 78, 60, 66, 30);
        resetBtn.backgroundColor = [UIColor colorWithWhite:0.32 alpha:0.92];
        resetBtn.layer.cornerRadius = 8.0;
        resetBtn.titleLabel.font = [UIFont boldSystemFontOfSize:12.0];
        [resetBtn setTitle:@"Reset" forState:UIControlStateNormal];
        [resetBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [resetBtn addTarget:self action:@selector(rr_resetStopwatch) forControlEvents:UIControlEventTouchUpInside];

        [watchPage addSubview:watchLabel];
        [watchPage addSubview:startStopBtn];
        [watchPage addSubview:resetBtn];
        [card addSubview:watchPage];

        [self addSubview:card];

        objc_setAssociatedObject(self, kClockViewKey, card, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kModeControlKey, modeControl, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kClockPageKey, clockPage, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kWatchPageKey, watchPage, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kTimeLabelKey, timeLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kDateLabelKey, dateLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kBatteryLabelKey, batteryLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kWatchLabelKey, watchLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kStartStopBtnKey, startStopBtn, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kResetBtnKey, resetBtn, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        // Enable battery monitoring and register live notifications
        [UIDevice currentDevice].batteryMonitoringEnabled = YES;
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(rr_updateClockAndBatteryText)
                                                     name:UIDeviceBatteryLevelDidChangeNotification
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(rr_updateClockAndBatteryText)
                                                     name:UIDeviceBatteryStateDidChangeNotification
                                                   object:nil];

        [self rr_updateClockAndBatteryText];

        NSTimer *timer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                          target:self
                                                        selector:@selector(rr_updateClockAndBatteryText)
                                                        userInfo:nil
                                                         repeats:YES];
        [[NSRunLoop mainRunLoop] addTimer:timer forMode:NSRunLoopCommonModes];
        objc_setAssociatedObject(self, kClockTimerKey, timer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    if (self.bounds.size.width > 0 && self.bounds.size.height > 0) {
        card.center = CGPointMake(self.bounds.size.width * 0.5, self.bounds.size.height * 0.5);
        [self sendSubviewToBack:card];
    }

    if ([self rr_isPageVisible]) {
        [self rr_startNeonLoopIfNeeded];
    } else {
        [self rr_stopNeonLoop];
    }
}

%new
- (void)rr_setupFullFrameRainbowBorderOnView:(UIView *)card {
    CGFloat pad = 6.0;
    CGRect outerBounds = CGRectInset(card.bounds, -pad, -pad);
    CGRect frameRect = CGRectInset(outerBounds, pad, pad);
    CGFloat r = 18.0;

    UIBezierPath *loopPath = [UIBezierPath bezierPathWithRoundedRect:frameRect cornerRadius:r];

    NSDictionary *noAnimActions = @{
        @"colors": [NSNull null],
        @"shadowColor": [NSNull null]
    };

    // Outer soft RGB rainbow bloom (full closed frame, no dash cutoff)
    CAGradientLayer *outerGrad = [CAGradientLayer layer];
    outerGrad.frame = outerBounds;
    outerGrad.startPoint = CGPointMake(0.0, 0.0);
    outerGrad.endPoint = CGPointMake(1.0, 1.0);
    outerGrad.actions = noAnimActions;

    CAShapeLayer *outerMask = [CAShapeLayer layer];
    outerMask.frame = outerGrad.bounds;
    outerMask.path = loopPath.CGPath;
    outerMask.fillColor = [UIColor clearColor].CGColor;
    outerMask.strokeColor = [UIColor whiteColor].CGColor;
    outerMask.lineWidth = 7.5;
    outerGrad.mask = outerMask;

    outerGrad.shadowColor = [UIColor cyanColor].CGColor;
    outerGrad.shadowRadius = 10.0;
    outerGrad.shadowOpacity = 0.95;
    outerGrad.shadowOffset = CGSizeZero;
    [card.layer addSublayer:outerGrad];

    // Inner bright RGB rainbow neon frame tube (full 360-degree closed loop)
    CAGradientLayer *coreGrad = [CAGradientLayer layer];
    coreGrad.frame = outerBounds;
    coreGrad.startPoint = CGPointMake(0.0, 0.0);
    coreGrad.endPoint = CGPointMake(1.0, 1.0);
    coreGrad.actions = noAnimActions;

    CAShapeLayer *coreMask = [CAShapeLayer layer];
    coreMask.frame = coreGrad.bounds;
    coreMask.path = loopPath.CGPath;
    coreMask.fillColor = [UIColor clearColor].CGColor;
    coreMask.strokeColor = [UIColor whiteColor].CGColor;
    coreMask.lineWidth = 3.0;
    coreGrad.mask = coreMask;

    [card.layer addSublayer:coreGrad];

    objc_setAssociatedObject(self, kNeonGradOuterKey, outerGrad, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, kNeonGradCoreKey, coreGrad, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, kNeonHueKey, @(0.0), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    [self rr_startNeonLoopIfNeeded];
}

%new
- (void)rr_startNeonLoopIfNeeded {
    CADisplayLink *existing = objc_getAssociatedObject(self, kNeonDisplayLinkKey);
    if (existing) return;

    objc_setAssociatedObject(self, kNeonLastTimestampKey, @(CACurrentMediaTime()), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CADisplayLink *link = [CADisplayLink displayLinkWithTarget:self selector:@selector(rr_stepNeonAt60FPS:)];
    [link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    objc_setAssociatedObject(self, kNeonDisplayLinkKey, link, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (void)rr_stopNeonLoop {
    CADisplayLink *existing = objc_getAssociatedObject(self, kNeonDisplayLinkKey);
    if (existing) {
        [existing invalidate];
        objc_setAssociatedObject(self, kNeonDisplayLinkKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

%new
- (void)rr_stepNeonAt60FPS:(CADisplayLink *)link {
    if (![self rr_isPageVisible]) {
        [self rr_stopNeonLoop];
        return;
    }

    CAGradientLayer *outerGrad = objc_getAssociatedObject(self, kNeonGradOuterKey);
    CAGradientLayer *coreGrad = objc_getAssociatedObject(self, kNeonGradCoreKey);
    if (!outerGrad || !coreGrad) return;

    CFTimeInterval now = link.timestamp;
    CFTimeInterval last = [objc_getAssociatedObject(self, kNeonLastTimestampKey) doubleValue];
    CFTimeInterval dt = (last > 0) ? (now - last) : (1.0 / 60.0);
    if (dt <= 0 || dt > 0.1) dt = 1.0 / 60.0;
    objc_setAssociatedObject(self, kNeonLastTimestampKey, @(now), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    CGFloat spinSpeed = fabs([self rr_velocity]);
    CGFloat speedBoost = 1.0 + MIN(3.0, spinSpeed * 0.35);

    // Smooth continuous 0.0 -> 1.0 RGB spectrum rotation around the entire border
    CGFloat baseHue = [objc_getAssociatedObject(self, kNeonHueKey) doubleValue];
    baseHue += (0.22 * speedBoost) * dt;
    while (baseHue >= 1.0) baseHue -= 1.0;
    objc_setAssociatedObject(self, kNeonHueKey, @(baseHue), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    NSMutableArray *coreColors = [NSMutableArray arrayWithCapacity:6];
    NSMutableArray *outerColors = [NSMutableArray arrayWithCapacity:6];

    for (int i = 0; i < 6; i++) {
        CGFloat h = baseHue + (i * 0.20);
        while (h >= 1.0) h -= 1.0;
        [coreColors addObject:(id)[UIColor colorWithHue:h saturation:0.92 brightness:1.0 alpha:1.0].CGColor];
        [outerColors addObject:(id)[UIColor colorWithHue:h saturation:1.0 brightness:1.0 alpha:0.55].CGColor];
    }

    coreGrad.colors = coreColors;
    outerGrad.colors = outerColors;
    outerGrad.shadowColor = (__bridge CGColorRef)coreColors[0];
}

%new
- (void)rr_modeChanged:(UISegmentedControl *)sender {
    UIView *clockPage = objc_getAssociatedObject(self, kClockPageKey);
    UIView *watchPage = objc_getAssociatedObject(self, kWatchPageKey);
    if (!clockPage || !watchPage) return;

    BOOL showWatch = (sender.selectedSegmentIndex == 1);
    UIView *fromView = showWatch ? clockPage : watchPage;
    UIView *toView = showWatch ? watchPage : clockPage;

    [UIView transitionWithView:fromView.superview
                      duration:0.32
                       options:UIViewAnimationOptionTransitionFlipFromLeft | UIViewAnimationOptionShowHideTransitionViews
                    animations:^{
                        fromView.hidden = YES;
                        toView.hidden = NO;
                    }
                    completion:nil];
}

%new
- (void)rr_updateClockAndBatteryText {
    UILabel *timeLabel = objc_getAssociatedObject(self, kTimeLabelKey);
    UILabel *dateLabel = objc_getAssociatedObject(self, kDateLabelKey);
    UILabel *batteryLabel = objc_getAssociatedObject(self, kBatteryLabelKey);
    if (!timeLabel || !dateLabel) return;

    NSDate *now = [NSDate date];

    static NSDateFormatter *timeFormatter = nil;
    static NSDateFormatter *dateFormatter = nil;
    if (!timeFormatter) {
        timeFormatter = [[NSDateFormatter alloc] init];
        [timeFormatter setDateFormat:@"HH:mm"];
    }
    if (!dateFormatter) {
        dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateFormat:@"EEE, MMM d"];
    }

    timeLabel.text = [timeFormatter stringFromDate:now];
    dateLabel.text = [dateFormatter stringFromDate:now];

    if (batteryLabel) {
        UIDevice *device = [UIDevice currentDevice];
        if (!device.batteryMonitoringEnabled) {
            device.batteryMonitoringEnabled = YES;
        }
        float rawLevel = device.batteryLevel;
        NSInteger percent = (rawLevel >= 0.0f) ? (NSInteger)roundf(rawLevel * 100.0f) : 100;
        UIDeviceBatteryState state = device.batteryState;
        BOOL isCharging = (state == UIDeviceBatteryStateCharging || state == UIDeviceBatteryStateFull);

        if (isCharging) {
            // Green with lightning charging symbol when plugged in
            batteryLabel.textColor = [UIColor colorWithRed:0.22 green:0.96 blue:0.42 alpha:1.0];
            batteryLabel.text = [NSString stringWithFormat:@"\u26A1 %ld%%", (long)percent];
        } else {
            // Red when unplugged / not charging
            batteryLabel.textColor = [UIColor colorWithRed:1.0 green:0.30 blue:0.30 alpha:1.0];
            batteryLabel.text = [NSString stringWithFormat:@"%ld%%", (long)percent];
        }
    }
}

%new
- (void)rr_toggleStopwatch {
    BOOL running = [objc_getAssociatedObject(self, kWatchRunningKey) boolValue];
    UIButton *startStopBtn = objc_getAssociatedObject(self, kStartStopBtnKey);

    if (!running) {
        objc_setAssociatedObject(self, kWatchRunningKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kWatchStartTimeKey, @(CACurrentMediaTime()), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        if (startStopBtn) {
            [startStopBtn setTitle:@"Pause" forState:UIControlStateNormal];
            startStopBtn.backgroundColor = [UIColor colorWithRed:0.88 green:0.52 blue:0.12 alpha:0.95];
        }

        CADisplayLink *link = objc_getAssociatedObject(self, kWatchDisplayLinkKey);
        if (!link) {
            link = [CADisplayLink displayLinkWithTarget:self selector:@selector(rr_updateStopwatchDisplay:)];
            [link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
            objc_setAssociatedObject(self, kWatchDisplayLinkKey, link, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    } else {
        CFTimeInterval start = [objc_getAssociatedObject(self, kWatchStartTimeKey) doubleValue];
        CFTimeInterval acc = [objc_getAssociatedObject(self, kWatchAccumulatedKey) doubleValue];
        acc += (CACurrentMediaTime() - start);

        objc_setAssociatedObject(self, kWatchAccumulatedKey, @(acc), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kWatchRunningKey, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        if (startStopBtn) {
            [startStopBtn setTitle:@"Start" forState:UIControlStateNormal];
            startStopBtn.backgroundColor = [UIColor colorWithRed:0.16 green:0.72 blue:0.32 alpha:0.95];
        }

        CADisplayLink *link = objc_getAssociatedObject(self, kWatchDisplayLinkKey);
        if (link) {
            [link invalidate];
            objc_setAssociatedObject(self, kWatchDisplayLinkKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    }
}

%new
- (void)rr_resetStopwatch {
    BOOL running = [objc_getAssociatedObject(self, kWatchRunningKey) boolValue];
    objc_setAssociatedObject(self, kWatchAccumulatedKey, @(0.0), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    if (running) {
        objc_setAssociatedObject(self, kWatchStartTimeKey, @(CACurrentMediaTime()), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    UILabel *watchLabel = objc_getAssociatedObject(self, kWatchLabelKey);
    if (watchLabel) {
        watchLabel.text = @"00:00.00";
    }
}

%new
- (void)rr_updateStopwatchDisplay:(CADisplayLink *)link {
    UILabel *watchLabel = objc_getAssociatedObject(self, kWatchLabelKey);
    if (!watchLabel) return;

    CFTimeInterval start = [objc_getAssociatedObject(self, kWatchStartTimeKey) doubleValue];
    CFTimeInterval acc = [objc_getAssociatedObject(self, kWatchAccumulatedKey) doubleValue];
    CFTimeInterval elapsed = acc + (CACurrentMediaTime() - start);

    NSInteger totalHundredths = (NSInteger)(elapsed * 100.0);
    NSInteger minutes = (totalHundredths / 6000) % 100;
    NSInteger seconds = (totalHundredths / 100) % 60;
    NSInteger hundredths = totalHundredths % 100;

    watchLabel.text = [NSString stringWithFormat:@"%02ld:%02ld.%02ld", (long)minutes, (long)seconds, (long)hundredths];
}

%new
- (void)rr_stopAllSpinning {
    NSTimer *idleTimer = objc_getAssociatedObject(self, kAutoSpinTimerKey);
    if (idleTimer) {
        [idleTimer invalidate];
        objc_setAssociatedObject(self, kAutoSpinTimerKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    [self rr_setAutoSpinning:NO];
    [self rr_setVelocity:0.0];

    CADisplayLink *existingLink = objc_getAssociatedObject(self, kDisplayLinkKey);
    if (existingLink) {
        [existingLink invalidate];
        objc_setAssociatedObject(self, kDisplayLinkKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

%new
- (void)rr_scheduleAutoSpinAfterDelay {
    NSTimer *existing = objc_getAssociatedObject(self, kAutoSpinTimerKey);
    if (existing) {
        [existing invalidate];
    }

    if (![self rr_isPageVisible]) return;

    NSTimer *idleTimer = [NSTimer scheduledTimerWithTimeInterval:0.5
                                                          target:self
                                                        selector:@selector(rr_startAutoSpin)
                                                        userInfo:nil
                                                         repeats:NO];
    [[NSRunLoop mainRunLoop] addTimer:idleTimer forMode:NSRunLoopCommonModes];
    objc_setAssociatedObject(self, kAutoSpinTimerKey, idleTimer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (void)rr_startAutoSpin {
    objc_setAssociatedObject(self, kAutoSpinTimerKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (![self rr_isPageVisible]) return;

    [self rr_setAutoSpinning:YES];
    [self rr_setVelocity:2.00];
    [self rr_ensureDisplayLinkRunning];
}

%new
- (void)rr_ensureDisplayLinkRunning {
    CADisplayLink *existingLink = objc_getAssociatedObject(self, kDisplayLinkKey);
    if (!existingLink) {
        objc_setAssociatedObject(self, kLastTimestampKey, @(CACurrentMediaTime()), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        CADisplayLink *link = [CADisplayLink displayLinkWithTarget:self selector:@selector(rr_stepAnimation:)];
        [link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
        objc_setAssociatedObject(self, kDisplayLinkKey, link, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

%new
- (void)rr_layoutRadialIcons {
    if ([self rr_isDock]) return;

    NSArray *iconViews = objc_getAssociatedObject(self, kCachedIconViewsKey);
    if (!iconViews || iconViews.count == 0) {
        [self rr_refreshIconViewsCache];
        iconViews = objc_getAssociatedObject(self, kCachedIconViewsKey);
    }

    NSUInteger count = iconViews.count;
    if (count == 0) return;

    CGFloat width = self.bounds.size.width;
    CGFloat height = self.bounds.size.height;
    if (width <= 0 || height <= 0) return;

    CGFloat centerX = width * 0.5;
    CGFloat centerY = height * 0.5;
    CGFloat radius = MIN(width, height) * 0.42;
    CGFloat baseAngle = [self rr_angle];
    CGFloat step = (2.0 * M_PI) / (CGFloat)count;

    CGFloat circumference = 2.0 * M_PI * radius;
    CGFloat iconWidth = ((UIView *)iconViews[0]).bounds.size.width;
    CGFloat scale = 1.0;
    if (iconWidth > 0 && (iconWidth * count) > (circumference * 0.85)) {
        scale = (circumference * 0.85) / (iconWidth * count);
        scale = MAX(0.55, MIN(1.0, scale));
    }

    [CATransaction begin];
    [CATransaction setDisableActions:YES];

    for (NSUInteger i = 0; i < count; i++) {
        UIView *iconView = iconViews[i];
        CGFloat theta = baseAngle + (i * step) - M_PI_2;

        CGFloat x = centerX + radius * cos(theta);
        CGFloat y = centerY + radius * sin(theta);

        CALayer *layer = iconView.layer;
        layer.position = CGPointMake(x, y);

        CGFloat rotation = theta + M_PI_2;
        CGAffineTransform transform = CGAffineTransformMakeRotation(rotation);
        if (scale < 0.999) {
            transform = CGAffineTransformScale(transform, scale, scale);
        }
        layer.affineTransform = transform;
    }

    [CATransaction commit];
}

%new
- (void)rr_handlePan:(UIPanGestureRecognizer *)gesture {
    if (![self rr_isPageVisible]) return;

    CGPoint center = CGPointMake(self.bounds.size.width * 0.5, self.bounds.size.height * 0.5);
    CGPoint location = [gesture locationInView:self];
    CGPoint velocity = [gesture velocityInView:self];

    CGFloat dx = location.x - center.x;
    CGFloat dy = location.y - center.y;
    CGFloat distSq = dx * dx + dy * dy;

    if (gesture.state == UIGestureRecognizerStateBegan) {
        [self rr_stopAllSpinning];
    } else if (gesture.state == UIGestureRecognizerStateChanged) {
        CGPoint translation = [gesture translationInView:self];
        [gesture setTranslation:CGPointZero inView:self];

        if (distSq > 64.0) {
            CGFloat dTheta = (dx * translation.y - dy * translation.x) / distSq;
            [self rr_setAngle:[self rr_angle] + dTheta];
            [self rr_layoutRadialIcons];
        }
    } else if (gesture.state == UIGestureRecognizerStateEnded || gesture.state == UIGestureRecognizerStateCancelled || gesture.state == UIGestureRecognizerStateFailed) {
        if (distSq > 64.0) {
            CGFloat angularVel = (dx * velocity.y - dy * velocity.x) / distSq;
            angularVel = MAX(-15.0, MIN(15.0, angularVel));
            [self rr_setAutoSpinning:NO];
            [self rr_setVelocity:angularVel];
            [self rr_ensureDisplayLinkRunning];
        } else {
            [self rr_scheduleAutoSpinAfterDelay];
        }
    }
}

%new
- (void)rr_stepAnimation:(CADisplayLink *)link {
    if (![self rr_isPageVisible]) {
        [self rr_stopAllSpinning];
        return;
    }

    CFTimeInterval now = link.timestamp;
    CFTimeInterval last = [objc_getAssociatedObject(self, kLastTimestampKey) doubleValue];
    CFTimeInterval dt = (last > 0) ? (now - last) : (1.0 / 60.0);
    if (dt <= 0 || dt > 0.1) dt = 1.0 / 60.0;
    objc_setAssociatedObject(self, kLastTimestampKey, @(now), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    if ([self rr_isAutoSpinning]) {
        CGFloat vel = [self rr_velocity];
        [self rr_setAngle:[self rr_angle] + vel * dt];
        [self rr_layoutRadialIcons];
        return;
    }

    CGFloat vel = [self rr_velocity];
    if (fabs(vel) < 0.05) {
        [link invalidate];
        objc_setAssociatedObject(self, kDisplayLinkKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self rr_setVelocity:0.0];
        [self rr_scheduleAutoSpinAfterDelay];
        return;
    }

    [self rr_setAngle:[self rr_angle] + vel * dt];
    [self rr_setVelocity:vel * pow(0.94, dt * 60.0)];
    [self rr_layoutRadialIcons];
}

%end

%hook SBIconScrollView

- (void)layoutSubviews {
    %orig;
    for (UIView *subview in [self.subviews copy]) {
        if ([subview isKindOfClass:objc_getClass("SBIconListView")]) {
            [(SBIconListView *)subview rr_onPageBecameVisible];
        }
    }
}

%end
