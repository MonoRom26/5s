#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

@interface SBIconView : UIView
@end

@interface SBIconListView : UIView
- (NSArray *)icons;
- (SBIconView *)viewForIcon:(id)icon;
@end

@interface SBIconScrollView : UIScrollView
@end

@interface UISegmentedControl (LegacyCompat)
- (void)setSelectedSegmentTintColor:(UIColor *)color;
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
static const void *kNeonRainbowSegmentsKey = &kNeonRainbowSegmentsKey;
static const void *kNeonRainbowGlowsKey = &kNeonRainbowGlowsKey;
static const void *kNeonHueOffsetKey = &kNeonHueOffsetKey;
static const void *kNeonDisplayLinkKey = &kNeonDisplayLinkKey;
static const void *kNeonLastTimestampKey = &kNeonLastTimestampKey;
static const void *kCachedIconViewsKey = &kCachedIconViewsKey;
static const void *kIsUpdatingScrollKey = &kIsUpdatingScrollKey;

#define kRainbowSegmentCount 12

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
- (void)rr_layoutRadialIcons;
- (void)rr_setupWheelIfNeeded;
- (void)rr_setupCenterCardIfNeeded;
- (void)rr_setupNeonBorderOnView:(UIView *)card;
- (void)rr_startNeonLoopIfNeeded;
- (void)rr_stopNeonLoop;
- (void)rr_stepNeonAt60FPS:(CADisplayLink *)link;
- (void)rr_modeChanged:(UISegmentedControl *)sender;
- (void)rr_updateClockText;
- (void)rr_updateBatteryStatus;
- (void)rr_toggleStopwatch;
- (void)rr_resetStopwatch;
- (void)rr_updateStopwatchDisplay:(CADisplayLink *)link;
- (void)rr_stopAllSpinning;
- (void)rr_scheduleAutoSpinAfterDelay;
- (void)rr_startAutoSpin;
- (void)rr_ensureDisplayLinkRunning;
- (void)rr_handlePan:(UIPanGestureRecognizer *)gesture;
- (void)rr_stepAnimation:(CADisplayLink *)link;
- (void)rr_onVisibilityChanged;
- (UIScrollView *)rr_parentScrollView;
@end

%hook SBIconListView

- (void)layoutIconsNow {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
}

- (void)layoutIconsIfNeeded:(double)arg1 animationType:(long long)arg2 options:(unsigned long long)arg3 {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
}

- (void)layoutIconsIfNeeded:(double)arg1 domino:(BOOL)arg2 {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
}

- (void)layoutIconsIfNeeded {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
}

- (void)layoutSubviews {
    %orig;
    if ([self rr_isDock]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
}

- (void)didMoveToWindow {
    %orig;
    if ([self rr_isDock]) return;

    if (!self.window) {
        [self rr_stopAllSpinning];
        [self rr_stopNeonLoop];
        NSTimer *clockTimer = objc_getAssociatedObject(self, kClockTimerKey);
        if (clockTimer) {
            [clockTimer invalidate];
            objc_setAssociatedObject(self, kClockTimerKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        [[NSNotificationCenter defaultCenter] removeObserver:self name:UIDeviceBatteryLevelDidChangeNotification object:nil];
        [[NSNotificationCenter defaultCenter] removeObserver:self name:UIDeviceBatteryStateDidChangeNotification object:nil];
    } else {
        [self rr_refreshIconViewsCache];
        [self rr_setupWheelIfNeeded];
        [self rr_setupCenterCardIfNeeded];
        [self rr_layoutRadialIcons];
        [self rr_onVisibilityChanged];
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
    if (dockClass && [self isKindOfClass:dockClass]) return YES;

    Class floatingDockClass = objc_getClass("SBFloatingDockIconListView");
    if (floatingDockClass && [self isKindOfClass:floatingDockClass]) return YES;

    if ([NSStringFromClass([self class]) rangeOfString:@"Dock"].location != NSNotFound) return YES;
    if (self.bounds.size.height > 0 && self.bounds.size.height < 145.0) return YES;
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
    if (CGRectIsNull(intersection) || intersection.size.width < (self.bounds.size.width * 0.35)) {
        return NO;
    }
    return YES;
}

%new
- (void)rr_onVisibilityChanged {
    if ([self rr_isDock]) return;

    if ([self rr_isPageVisible]) {
        [self rr_refreshIconViewsCache];
        [self rr_layoutRadialIcons];
        [self rr_updateClockText];
        [self rr_updateBatteryStatus];
        [self rr_startNeonLoopIfNeeded];

        if (![self rr_isAutoSpinning] && fabs([self rr_velocity]) < 0.05) {
            [self rr_scheduleAutoSpinAfterDelay];
        }
    } else {
        [self rr_stopAllSpinning];
        [self rr_stopNeonLoop];
    }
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
    if (!iconViewClass) return;

    NSArray *subviewsSnapshot = [self.subviews copy];
    NSMutableArray *iconViews = [NSMutableArray arrayWithCapacity:subviewsSnapshot.count];
    for (UIView *subview in subviewsSnapshot) {
        if ([subview isKindOfClass:iconViewClass] && !subview.hidden) {
            [iconViews addObject:subview];
        }
    }
    objc_setAssociatedObject(self, kCachedIconViewsKey, iconViews, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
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
        CGFloat cardW = 168.0;
        CGFloat cardH = 136.0;
        card = [[UIView alloc] initWithFrame:CGRectMake(0, 0, cardW, cardH)];
        card.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.82];
        card.layer.cornerRadius = 18.0;
        card.clipsToBounds = NO;
        card.userInteractionEnabled = YES;

        [self rr_setupNeonBorderOnView:card];

        UISegmentedControl *modeControl = [[UISegmentedControl alloc] initWithItems:@[@"Clock", @"Watch"]];
        modeControl.frame = CGRectMake(12, 8, cardW - 24, 24);
        modeControl.selectedSegmentIndex = 0;
        if ([modeControl respondsToSelector:@selector(setSelectedSegmentTintColor:)]) {
            [modeControl setSelectedSegmentTintColor:[UIColor colorWithRed:0.0 green:0.88 blue:1.0 alpha:0.9]];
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

        // Clock View Page (Time + Date + Live Battery)
        UIView *clockPage = [[UIView alloc] initWithFrame:CGRectMake(0, 34, cardW, cardH - 34)];
        clockPage.backgroundColor = [UIColor clearColor];

        UILabel *timeLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 2, cardW - 8, 42)];
        timeLabel.backgroundColor = [UIColor clearColor];
        timeLabel.textColor = [UIColor whiteColor];
        timeLabel.textAlignment = NSTextAlignmentCenter;
        timeLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:35.0] ?: [UIFont systemFontOfSize:35.0];
        timeLabel.shadowColor = [UIColor colorWithWhite:0.0 alpha:0.7];
        timeLabel.shadowOffset = CGSizeMake(0, 1);

        UILabel *dateLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 45, cardW - 8, 20)];
        dateLabel.backgroundColor = [UIColor clearColor];
        dateLabel.textColor = [UIColor colorWithRed:0.75 green:0.95 blue:1.0 alpha:0.95];
        dateLabel.textAlignment = NSTextAlignmentCenter;
        dateLabel.font = [UIFont fontWithName:@"HelveticaNeue-Medium" size:13.0] ?: [UIFont boldSystemFontOfSize:13.0];

        UILabel *batteryLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 68, cardW - 8, 22)];
        batteryLabel.backgroundColor = [UIColor clearColor];
        batteryLabel.textColor = [UIColor colorWithRed:1.0 green:0.24 blue:0.24 alpha:1.0];
        batteryLabel.textAlignment = NSTextAlignmentCenter;
        batteryLabel.font = [UIFont boldSystemFontOfSize:13.0];
        batteryLabel.shadowColor = [UIColor colorWithWhite:0.0 alpha:0.75];
        batteryLabel.shadowOffset = CGSizeMake(0, 1);

        [clockPage addSubview:timeLabel];
        [clockPage addSubview:dateLabel];
        [clockPage addSubview:batteryLabel];
        [card addSubview:clockPage];

        // Stopwatch ("Watch") View Page
        UIView *watchPage = [[UIView alloc] initWithFrame:CGRectMake(0, 34, cardW, cardH - 34)];
        watchPage.backgroundColor = [UIColor clearColor];
        watchPage.hidden = YES;

        UILabel *watchLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 6, cardW - 8, 42)];
        watchLabel.backgroundColor = [UIColor clearColor];
        watchLabel.textColor = [UIColor whiteColor];
        watchLabel.textAlignment = NSTextAlignmentCenter;
        watchLabel.text = @"00:00.00";
        watchLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:30.0] ?: [UIFont systemFontOfSize:30.0];
        watchLabel.adjustsFontSizeToFitWidth = YES;

        UIButton *startStopBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        startStopBtn.frame = CGRectMake(12, 56, 66, 28);
        startStopBtn.backgroundColor = [UIColor colorWithRed:0.16 green:0.72 blue:0.32 alpha:0.95];
        startStopBtn.layer.cornerRadius = 8.0;
        startStopBtn.titleLabel.font = [UIFont boldSystemFontOfSize:12.0];
        [startStopBtn setTitle:@"Start" forState:UIControlStateNormal];
        [startStopBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [startStopBtn addTarget:self action:@selector(rr_toggleStopwatch) forControlEvents:UIControlEventTouchUpInside];

        UIButton *resetBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        resetBtn.frame = CGRectMake(cardW - 78, 56, 66, 28);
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

        [UIDevice currentDevice].batteryMonitoringEnabled = YES;
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(rr_updateBatteryStatus)
                                                     name:UIDeviceBatteryLevelDidChangeNotification
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(rr_updateBatteryStatus)
                                                     name:UIDeviceBatteryStateDidChangeNotification
                                                   object:nil];

        [self rr_updateClockText];
        [self rr_updateBatteryStatus];
    }

    NSTimer *existingTimer = objc_getAssociatedObject(self, kClockTimerKey);
    if (!existingTimer && self.window) {
        NSTimer *timer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                          target:self
                                                        selector:@selector(rr_updateClockText)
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
- (void)rr_setupNeonBorderOnView:(UIView *)card {
    UIBezierPath *loopPath = [UIBezierPath bezierPathWithRoundedRect:card.bounds cornerRadius:18.0];

    NSDictionary *noAnimActions = @{
        @"strokeColor": [NSNull null],
        @"shadowColor": [NSNull null]
    };

    NSMutableArray *glowLayers = [NSMutableArray arrayWithCapacity:kRainbowSegmentCount];
    NSMutableArray *coreLayers = [NSMutableArray arrayWithCapacity:kRainbowSegmentCount];

    CGFloat step = 1.0 / (CGFloat)kRainbowSegmentCount;
    // Slight overlap (1.15x) so all 12 rainbow segments blend seamlessly around all 4 corners
    CGFloat span = step * 1.15;

    for (NSInteger i = 0; i < kRainbowSegmentCount; i++) {
        CGFloat start = i * step;
        CGFloat end = start + span;
        if (end > 1.0) end = 1.0;

        CGFloat hue = (CGFloat)i / (CGFloat)kRainbowSegmentCount;
        UIColor *segColor = [UIColor colorWithHue:hue saturation:1.0 brightness:1.0 alpha:1.0];

        // Outer neon bloom segment
        CAShapeLayer *glowSeg = [CAShapeLayer layer];
        glowSeg.frame = card.bounds;
        glowSeg.path = loopPath.CGPath;
        glowSeg.fillColor = [UIColor clearColor].CGColor;
        glowSeg.strokeColor = [segColor colorWithAlphaComponent:0.65].CGColor;
        glowSeg.lineWidth = 6.5;
        glowSeg.lineCap = kCALineCapRound;
        glowSeg.strokeStart = start;
        glowSeg.strokeEnd = end;
        glowSeg.shadowColor = segColor.CGColor;
        glowSeg.shadowRadius = 9.0;
        glowSeg.shadowOpacity = 1.0;
        glowSeg.shadowOffset = CGSizeZero;
        glowSeg.actions = noAnimActions;
        [card.layer addSublayer:glowSeg];
        [glowLayers addObject:glowSeg];

        // Crisp bright rainbow tube core segment
        CAShapeLayer *coreSeg = [CAShapeLayer layer];
        coreSeg.frame = card.bounds;
        coreSeg.path = loopPath.CGPath;
        coreSeg.fillColor = [UIColor clearColor].CGColor;
        coreSeg.strokeColor = segColor.CGColor;
        coreSeg.lineWidth = 2.6;
        coreSeg.lineCap = kCALineCapRound;
        coreSeg.strokeStart = start;
        coreSeg.strokeEnd = end;
        coreSeg.actions = noAnimActions;
        [card.layer addSublayer:coreSeg];
        [coreLayers addObject:coreSeg];
    }

    objc_setAssociatedObject(self, kNeonRainbowGlowsKey, glowLayers, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, kNeonRainbowSegmentsKey, coreLayers, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, kNeonHueOffsetKey, @(0.0), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    [self rr_startNeonLoopIfNeeded];
}

%new
- (void)rr_startNeonLoopIfNeeded {
    if (!self.window) return;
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
    if (!self.window || ![self rr_isPageVisible]) {
        [self rr_stopNeonLoop];
        return;
    }

    NSArray *glowLayers = objc_getAssociatedObject(self, kNeonRainbowGlowsKey);
    NSArray *coreLayers = objc_getAssociatedObject(self, kNeonRainbowSegmentsKey);
    if (!glowLayers || !coreLayers || coreLayers.count < kRainbowSegmentCount) return;

    CFTimeInterval now = link.timestamp;
    CFTimeInterval last = [objc_getAssociatedObject(self, kNeonLastTimestampKey) doubleValue];
    CFTimeInterval dt = (last > 0) ? (now - last) : (1.0 / 60.0);
    if (dt <= 0 || dt > 0.1) dt = 1.0 / 60.0;
    objc_setAssociatedObject(self, kNeonLastTimestampKey, @(now), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    CGFloat spinSpeed = fabs([self rr_velocity]);
    CGFloat speedBoost = 1.0 + MIN(3.0, spinSpeed * 0.35);

    CGFloat hueOffset = [objc_getAssociatedObject(self, kNeonHueOffsetKey) doubleValue];
    hueOffset += (0.28 * speedBoost) * dt;
    while (hueOffset >= 1.0) hueOffset -= 1.0;
    objc_setAssociatedObject(self, kNeonHueOffsetKey, @(hueOffset), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    for (NSInteger i = 0; i < kRainbowSegmentCount; i++) {
        CGFloat segHue = ((CGFloat)i / (CGFloat)kRainbowSegmentCount) - hueOffset;
        while (segHue < 0.0) segHue += 1.0;
        while (segHue >= 1.0) segHue -= 1.0;

        UIColor *segColor = [UIColor colorWithHue:segHue saturation:1.0 brightness:1.0 alpha:1.0];
        CAShapeLayer *glowSeg = glowLayers[i];
        CAShapeLayer *coreSeg = coreLayers[i];

        glowSeg.strokeColor = [segColor colorWithAlphaComponent:0.65].CGColor;
        glowSeg.shadowColor = segColor.CGColor;
        coreSeg.strokeColor = segColor.CGColor;
    }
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
- (void)rr_updateClockText {
    UILabel *timeLabel = objc_getAssociatedObject(self, kTimeLabelKey);
    UILabel *dateLabel = objc_getAssociatedObject(self, kDateLabelKey);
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
    [self rr_updateBatteryStatus];
}

%new
- (void)rr_updateBatteryStatus {
    UILabel *batteryLabel = objc_getAssociatedObject(self, kBatteryLabelKey);
    if (!batteryLabel) return;

    UIDevice *device = [UIDevice currentDevice];
    device.batteryMonitoringEnabled = YES;

    float level = device.batteryLevel;
    NSInteger percent = (level >= 0.0f) ? (NSInteger)roundf(level * 100.0f) : 100;
    UIDeviceBatteryState state = device.batteryState;
    BOOL isCharging = (state == UIDeviceBatteryStateCharging || state == UIDeviceBatteryStateFull);

    if (isCharging) {
        batteryLabel.textColor = [UIColor colorWithRed:0.20 green:0.95 blue:0.42 alpha:1.0];
        batteryLabel.text = [NSString stringWithFormat:@"\u26A1 %ld%%", (long)percent];
    } else {
        batteryLabel.textColor = [UIColor colorWithRed:1.0 green:0.24 blue:0.24 alpha:1.0];
        batteryLabel.text = [NSString stringWithFormat:@"%ld%%", (long)percent];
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
    if (!self.window) {
        [link invalidate];
        objc_setAssociatedObject(self, kWatchDisplayLinkKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return;
    }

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

    if (!self.window || ![self rr_isPageVisible]) return;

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
    if (!self.window || ![self rr_isPageVisible]) return;

    [self rr_setAutoSpinning:YES];
    [self rr_setVelocity:2.00];
    [self rr_ensureDisplayLinkRunning];
}

%new
- (void)rr_ensureDisplayLinkRunning {
    if (!self.window) return;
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

    for (NSUInteger i = 0; i < count; i++) {
        UIView *iconView = iconViews[i];
        if (!iconView.superview) continue;

        CGFloat theta = baseAngle + (i * step) - M_PI_2;

        CGFloat x = centerX + radius * cos(theta);
        CGFloat y = centerY + radius * sin(theta);

        iconView.center = CGPointMake(x, y);

        CGFloat rotation = theta + M_PI_2;
        CGAffineTransform transform = CGAffineTransformMakeRotation(rotation);
        if (scale < 0.999) {
            transform = CGAffineTransformScale(transform, scale, scale);
        }
        iconView.transform = transform;
    }
}

%new
- (void)rr_handlePan:(UIPanGestureRecognizer *)gesture {
    if (!self.window || ![self rr_isPageVisible]) return;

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
    if (!self.window || ![self rr_isPageVisible]) {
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
    if ([objc_getAssociatedObject(self, kIsUpdatingScrollKey) boolValue]) return;
    objc_setAssociatedObject(self, kIsUpdatingScrollKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    Class listClass = objc_getClass("SBIconListView");
    if (listClass) {
        for (UIView *subview in [self.subviews copy]) {
            if ([subview isKindOfClass:listClass]) {
                [(SBIconListView *)subview rr_onVisibilityChanged];
            }
        }
    }

    objc_setAssociatedObject(self, kIsUpdatingScrollKey, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%end
