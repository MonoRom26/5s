#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

@interface SBIconView : UIView
@end

@interface SBIconScrollView : UIScrollView
@end

@interface SBIconListView : UIView
- (NSArray *)icons;
- (SBIconView *)viewForIcon:(id)icon;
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
static const void *kNeonGradLayerKey = &kNeonGradLayerKey;
static const void *kNeonBloomGradKey = &kNeonBloomGradKey;
static const void *kNeonHueKey = &kNeonHueKey;
static const void *kNeonDisplayLinkKey = &kNeonDisplayLinkKey;
static const void *kNeonLastTimestampKey = &kNeonLastTimestampKey;
static const void *kCachedIconViewsKey = &kCachedIconViewsKey;
static const void *kLayoutScheduledKey = &kLayoutScheduledKey;

static BOOL gScrollHookReentryGuard = NO;
static BOOL gBatteryMonitoringEnabled = NO;

@interface SBIconListView (RadialWheel) <UIGestureRecognizerDelegate>
- (BOOL)rr_isExcludedIconList;
- (BOOL)rr_isPageVisible;
- (CGFloat)rr_angle;
- (void)rr_setAngle:(CGFloat)angle;
- (CGFloat)rr_velocity;
- (void)rr_setVelocity:(CGFloat)velocity;
- (BOOL)rr_isAutoSpinning;
- (void)rr_setAutoSpinning:(BOOL)spinning;
- (void)rr_refreshIconViewsCache;
- (void)rr_scheduleInitialLayouts;
- (void)rr_layoutRadialIcons;
- (void)rr_setupWheelIfNeeded;
- (void)rr_setupCenterCardIfNeeded;
- (void)rr_setupSmoothNeonBorderOnView:(UIView *)card;
- (void)rr_startNeonLoopIfNeeded;
- (void)rr_stopNeonLoop;
- (void)rr_stepNeonAt60FPS:(CADisplayLink *)link;
- (void)rr_modeChanged:(UISegmentedControl *)sender;
- (void)rr_updateClockText;
- (void)rr_updateBatteryText;
- (void)rr_toggleStopwatch;
- (void)rr_resetStopwatch;
- (void)rr_updateStopwatchDisplay:(CADisplayLink *)link;
- (void)rr_stopAllSpinning;
- (void)rr_scheduleAutoSpinAfterDelay;
- (void)rr_startAutoSpin;
- (void)rr_ensureDisplayLinkRunning;
- (void)rr_onPageBecameVisible;
- (void)rr_onPageBecameHidden;
- (void)rr_handlePan:(UIPanGestureRecognizer *)gesture;
- (void)rr_stepAnimation:(CADisplayLink *)link;
- (UIScrollView *)rr_parentScrollView;
@end

%hook SBIconListView

- (void)layoutIconsNow {
    %orig;
    if ([self rr_isExcludedIconList]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_scheduleInitialLayouts];
}

- (void)layoutIconsIfNeeded:(double)arg1 animationType:(long long)arg2 options:(unsigned long long)arg3 {
    %orig;
    if ([self rr_isExcludedIconList]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_scheduleInitialLayouts];
}

- (void)layoutIconsIfNeeded:(double)arg1 domino:(BOOL)arg2 {
    %orig;
    if ([self rr_isExcludedIconList]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_scheduleInitialLayouts];
}

// iOS 13 - 14.3 layout hooks
- (void)layoutIconsIfNeeded {
    %orig;
    if ([self rr_isExcludedIconList]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    [self rr_scheduleInitialLayouts];
}

- (void)layoutSubviews {
    %orig;
    if ([self rr_isExcludedIconList]) return;
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
}

- (void)didMoveToWindow {
    %orig;
    if ([self rr_isExcludedIconList]) return;
    if (self.window) {
        [self rr_refreshIconViewsCache];
        [self rr_setupWheelIfNeeded];
        [self rr_setupCenterCardIfNeeded];
        [self rr_layoutRadialIcons];
        [self rr_scheduleInitialLayouts];
        if ([self rr_isPageVisible]) {
            [self rr_onPageBecameVisible];
        }
    } else {
        [self rr_onPageBecameHidden];
    }
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    if (![self rr_isExcludedIconList] && [self rr_isPageVisible]) {
        [self rr_stopAllSpinning];
    }
    %orig;
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    %orig;
    if (![self rr_isExcludedIconList] && [self rr_isPageVisible]) {
        [self rr_scheduleAutoSpinAfterDelay];
    }
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    %orig;
    if (![self rr_isExcludedIconList] && [self rr_isPageVisible]) {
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
- (BOOL)rr_isExcludedIconList {
    NSString *clsName = NSStringFromClass([self class]);

    // 1. Exclude all Docks (iOS 6-14)
    if ([clsName rangeOfString:@"Dock"].location != NSNotFound) {
        return YES;
    }

    // 2. Exclude Folders & App Library pods/containers (iOS 6-14.3)
    if ([clsName rangeOfString:@"Folder"].location != NSNotFound ||
        [clsName rangeOfString:@"Library"].location != NSNotFound ||
        [clsName rangeOfString:@"Pod"].location != NSNotFound ||
        [clsName rangeOfString:@"Category"].location != NSNotFound ||
        [clsName rangeOfString:@"Modal"].location != NSNotFound ||
        [clsName rangeOfString:@"Widget"].location != NSNotFound ||
        [clsName rangeOfString:@"Today"].location != NSNotFound ||
        [clsName rangeOfString:@"Search"].location != NSNotFound) {
        return YES;
    }

    // 3. Walk superview hierarchy to skip App Library, Folders, Widgets, and Dock containers
    UIView *parent = self.superview;
    while (parent) {
        NSString *pName = NSStringFromClass([parent class]);
        if ([pName rangeOfString:@"Dock"].location != NSNotFound ||
            [pName rangeOfString:@"Folder"].location != NSNotFound ||
            [pName rangeOfString:@"Library"].location != NSNotFound ||
            [pName rangeOfString:@"Pod"].location != NSNotFound ||
            [pName rangeOfString:@"Category"].location != NSNotFound ||
            [pName rangeOfString:@"Today"].location != NSNotFound ||
            [pName rangeOfString:@"Widget"].location != NSNotFound ||
            [pName rangeOfString:@"Search"].location != NSNotFound) {
            return YES;
        }
        // Only root Home Screen pages sit directly inside SBIconScrollView
        if ([parent isKindOfClass:objc_getClass("SBIconScrollView")]) {
            break;
        }
        parent = parent.superview;
    }

    // 4. Exclude compact views (docks, small folder grids, library pods < 260pt tall)
    if (self.bounds.size.height > 0 && self.bounds.size.height < 260.0) {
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
    NSMutableArray *iconViews = [NSMutableArray arrayWithCapacity:self.subviews.count];
    for (UIView *subview in self.subviews) {
        if ([subview isKindOfClass:iconViewClass] && !subview.hidden) {
            // Rasterize icon view layer once on GPU for lag-free 60fps rotation
            if (!subview.layer.shouldRasterize) {
                subview.layer.shouldRasterize = YES;
                subview.layer.rasterizationScale = [UIScreen mainScreen].scale;
            }
            [iconViews addObject:subview];
        }
    }
    objc_setAssociatedObject(self, kCachedIconViewsKey, iconViews, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (void)rr_scheduleInitialLayouts {
    if ([objc_getAssociatedObject(self, kLayoutScheduledKey) boolValue]) return;
    objc_setAssociatedObject(self, kLayoutScheduledKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    __weak SBIconListView *weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.12 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        SBIconListView *strongSelf = weakSelf;
        if (!strongSelf || [strongSelf rr_isExcludedIconList]) return;
        [strongSelf rr_refreshIconViewsCache];
        [strongSelf rr_layoutRadialIcons];
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.45 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        SBIconListView *strongSelf = weakSelf;
        if (!strongSelf || [strongSelf rr_isExcludedIconList]) return;
        [strongSelf rr_refreshIconViewsCache];
        [strongSelf rr_layoutRadialIcons];
        if ([strongSelf rr_isPageVisible]) {
            [strongSelf rr_onPageBecameVisible];
        }
    });
}

%new
- (void)rr_onPageBecameVisible {
    [self rr_refreshIconViewsCache];
    [self rr_layoutRadialIcons];
    [self rr_startNeonLoopIfNeeded];
    [self rr_updateBatteryText];

    CADisplayLink *spinLink = objc_getAssociatedObject(self, kDisplayLinkKey);
    NSTimer *idleTimer = objc_getAssociatedObject(self, kAutoSpinTimerKey);
    if (!spinLink && !idleTimer) {
        [self rr_scheduleAutoSpinAfterDelay];
    }
}

%new
- (void)rr_onPageBecameHidden {
    [self rr_stopAllSpinning];
    [self rr_stopNeonLoop];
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

    if ([self rr_isPageVisible]) {
        [self rr_scheduleAutoSpinAfterDelay];
    }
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

    if (dist > (ringRadius * 0.52)) {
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
        if (!gBatteryMonitoringEnabled) {
            [UIDevice currentDevice].batteryMonitoringEnabled = YES;
            gBatteryMonitoringEnabled = YES;
        }

        CGFloat cardW = 168.0;
        CGFloat cardH = 142.0;
        card = [[UIView alloc] initWithFrame:CGRectMake(0, 0, cardW, cardH)];
        card.backgroundColor = [UIColor colorWithWhite:0.06 alpha:0.84];
        card.layer.cornerRadius = 20.0;
        card.clipsToBounds = NO;
        card.userInteractionEnabled = YES;

        [self rr_setupSmoothNeonBorderOnView:card];

        UISegmentedControl *modeControl = [[UISegmentedControl alloc] initWithItems:@[@"Clock", @"Watch"]];
        modeControl.frame = CGRectMake(12, 9, cardW - 24, 24);
        modeControl.selectedSegmentIndex = 0;
        if ([modeControl respondsToSelector:@selector(setSelectedSegmentTintColor:)]) {
            [modeControl setSelectedSegmentTintColor:[UIColor colorWithRed:0.0 green:0.88 blue:1.0 alpha:0.92]];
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

        UIView *clockPage = [[UIView alloc] initWithFrame:CGRectMake(0, 36, cardW, cardH - 36)];
        clockPage.backgroundColor = [UIColor clearColor];

        UILabel *timeLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 4, cardW - 8, 44)];
        timeLabel.backgroundColor = [UIColor clearColor];
        timeLabel.textColor = [UIColor whiteColor];
        timeLabel.textAlignment = NSTextAlignmentCenter;
        timeLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:37.0] ?: [UIFont systemFontOfSize:37.0];

        UILabel *dateLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 50, cardW - 8, 20)];
        dateLabel.backgroundColor = [UIColor clearColor];
        dateLabel.textColor = [UIColor colorWithWhite:0.88 alpha:0.95];
        dateLabel.textAlignment = NSTextAlignmentCenter;
        dateLabel.font = [UIFont fontWithName:@"HelveticaNeue-Medium" size:13.0] ?: [UIFont boldSystemFontOfSize:13.0];

        UILabel *batteryLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 74, cardW - 8, 22)];
        batteryLabel.backgroundColor = [UIColor clearColor];
        batteryLabel.textColor = [UIColor colorWithRed:0.20 green:0.95 blue:0.42 alpha:1.0];
        batteryLabel.textAlignment = NSTextAlignmentCenter;
        batteryLabel.font = [UIFont fontWithName:@"HelveticaNeue-Bold" size:13.5] ?: [UIFont boldSystemFontOfSize:13.5];

        [clockPage addSubview:timeLabel];
        [clockPage addSubview:dateLabel];
        [clockPage addSubview:batteryLabel];
        [card addSubview:clockPage];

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

        [self rr_updateClockText];
        [self rr_updateBatteryText];

        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(rr_updateBatteryText)
                                                     name:UIDeviceBatteryLevelDidChangeNotification
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(rr_updateBatteryText)
                                                     name:UIDeviceBatteryStateDidChangeNotification
                                                   object:nil];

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
- (void)rr_setupSmoothNeonBorderOnView:(UIView *)card {
    CGFloat w = card.bounds.size.width;
    CGFloat h = card.bounds.size.height;
    CGFloat r = 20.0;

    // Smooth diagonal rainbow gradient (0,0 -> 1,1) masked to rounded border ring
    // Works identically across iOS 6.1.3 through 14.3 with zero segments or seams
    NSArray *initialColors = @[
        (id)[UIColor colorWithHue:0.52 saturation:0.95 brightness:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithHue:0.78 saturation:0.95 brightness:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithHue:0.95 saturation:0.95 brightness:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithHue:0.14 saturation:0.95 brightness:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithHue:0.36 saturation:0.95 brightness:1.0 alpha:1.0].CGColor
    ];

    NSDictionary *noAnim = @{
        @"colors": [NSNull null],
        @"shadowColor": [NSNull null]
    };

    // Outer soft glow halo container
    UIView *bloomContainer = [[UIView alloc] initWithFrame:CGRectInset(card.bounds, -4.0, -4.0)];
    bloomContainer.backgroundColor = [UIColor clearColor];
    bloomContainer.userInteractionEnabled = NO;
    bloomContainer.layer.shadowColor = [UIColor colorWithHue:0.52 saturation:1.0 brightness:1.0 alpha:1.0].CGColor;
    bloomContainer.layer.shadowRadius = 10.0;
    bloomContainer.layer.shadowOpacity = 0.90;
    bloomContainer.layer.shadowOffset = CGSizeZero;
    bloomContainer.layer.actions = noAnim;
    [card insertSubview:bloomContainer atIndex:0];

    CAGradientLayer *bloomGrad = [CAGradientLayer layer];
    bloomGrad.frame = bloomContainer.bounds;
    bloomGrad.startPoint = CGPointMake(0.0, 0.0);
    bloomGrad.endPoint = CGPointMake(1.0, 1.0);
    bloomGrad.colors = initialColors;
    bloomGrad.actions = noAnim;

    CAShapeLayer *bloomMask = [CAShapeLayer layer];
    bloomMask.frame = bloomContainer.bounds;
    bloomMask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(bloomContainer.bounds, 4.0, 4.0) cornerRadius:r].CGPath;
    bloomMask.fillColor = [UIColor clearColor].CGColor;
    bloomMask.strokeColor = [UIColor whiteColor].CGColor;
    bloomMask.lineWidth = 6.0;
    bloomGrad.mask = bloomMask;
    [bloomContainer.layer addSublayer:bloomGrad];

    // Crisp inner multi-color RGB ring
    CAGradientLayer *crispGrad = [CAGradientLayer layer];
    crispGrad.frame = card.bounds;
    crispGrad.startPoint = CGPointMake(0.0, 0.0);
    crispGrad.endPoint = CGPointMake(1.0, 1.0);
    crispGrad.colors = initialColors;
    crispGrad.actions = noAnim;

    CAShapeLayer *crispMask = [CAShapeLayer layer];
    crispMask.frame = card.bounds;
    crispMask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, w, h) cornerRadius:r].CGPath;
    crispMask.fillColor = [UIColor clearColor].CGColor;
    crispMask.strokeColor = [UIColor whiteColor].CGColor;
    crispMask.lineWidth = 2.6;
    crispGrad.mask = crispMask;
    [card.layer addSublayer:crispGrad];

    objc_setAssociatedObject(self, kNeonGradLayerKey, crispGrad, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, kNeonBloomGradKey, bloomGrad, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, kNeonHueKey, @(0.52), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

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

    CAGradientLayer *crispGrad = objc_getAssociatedObject(self, kNeonGradLayerKey);
    CAGradientLayer *bloomGrad = objc_getAssociatedObject(self, kNeonBloomGradKey);
    if (!crispGrad || !bloomGrad) return;

    CFTimeInterval now = link.timestamp;
    CFTimeInterval last = [objc_getAssociatedObject(self, kNeonLastTimestampKey) doubleValue];
    CFTimeInterval dt = (last > 0) ? (now - last) : (1.0 / 60.0);
    if (dt <= 0 || dt > 0.1) dt = 1.0 / 60.0;
    objc_setAssociatedObject(self, kNeonLastTimestampKey, @(now), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    CGFloat spinSpeed = fabs([self rr_velocity]);
    CGFloat speedBoost = 1.0 + MIN(2.5, spinSpeed * 0.25);

    CGFloat baseHue = [objc_getAssociatedObject(self, kNeonHueKey) doubleValue];
    baseHue += (0.16 * speedBoost) * dt;
    while (baseHue >= 1.0) baseHue -= 1.0;
    objc_setAssociatedObject(self, kNeonHueKey, @(baseHue), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    CGFloat h0 = baseHue;
    CGFloat h1 = fmod(baseHue + 0.20, 1.0);
    CGFloat h2 = fmod(baseHue + 0.40, 1.0);
    CGFloat h3 = fmod(baseHue + 0.60, 1.0);
    CGFloat h4 = fmod(baseHue + 0.80, 1.0);

    NSArray *colors = @[
        (id)[UIColor colorWithHue:h0 saturation:0.95 brightness:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithHue:h1 saturation:0.95 brightness:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithHue:h2 saturation:0.95 brightness:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithHue:h3 saturation:0.95 brightness:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithHue:h4 saturation:0.95 brightness:1.0 alpha:1.0].CGColor
    ];

    crispGrad.colors = colors;
    bloomGrad.colors = colors;
    if (bloomGrad.superlayer) {
        bloomGrad.superlayer.shadowColor = [UIColor colorWithHue:h1 saturation:1.0 brightness:1.0 alpha:1.0].CGColor;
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
    [self rr_updateBatteryText];
}

%new
- (void)rr_updateBatteryText {
    UILabel *batteryLabel = objc_getAssociatedObject(self, kBatteryLabelKey);
    if (!batteryLabel) return;

    UIDevice *device = [UIDevice currentDevice];
    if (!device.batteryMonitoringEnabled) {
        device.batteryMonitoringEnabled = YES;
    }

    float level = device.batteryLevel;
    NSInteger pct = (level < 0.0f) ? 100 : (NSInteger)roundf(level * 100.0f);
    UIDeviceBatteryState state = device.batteryState;
    BOOL isCharging = (state == UIDeviceBatteryStateCharging || state == UIDeviceBatteryStateFull);

    if (isCharging) {
        batteryLabel.textColor = [UIColor colorWithRed:0.20 green:0.95 blue:0.42 alpha:1.0];
        batteryLabel.text = [NSString stringWithFormat:@"⚡ %ld%%", (long)pct];
    } else {
        batteryLabel.textColor = [UIColor colorWithRed:1.0 green:0.28 blue:0.28 alpha:1.0];
        batteryLabel.text = [NSString stringWithFormat:@"%ld%%", (long)pct];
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
    if ([self rr_isExcludedIconList]) return;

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

    // Update CALayer position & affineTransform directly with implicit actions disabled (eliminates UIKit layout lag)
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
    if (gScrollHookReentryGuard) return;
    gScrollHookReentryGuard = YES;

    for (UIView *subview in [self.subviews copy]) {
        if ([subview isKindOfClass:objc_getClass("SBIconListView")]) {
            SBIconListView *listView = (SBIconListView *)subview;
            if ([listView rr_isExcludedIconList]) continue;
            if ([listView rr_isPageVisible]) {
                [listView rr_onPageBecameVisible];
            } else {
                [listView rr_onPageBecameHidden];
            }
        }
    }

    gScrollHookReentryGuard = NO;
}

%end
