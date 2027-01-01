// Picture in Picture when leaving the app. iOS 15 and later.
// Reduced from YouPiP by SpicaT and PoomSmart (MIT, see LICENSE).
#import <AVKit/AVKit.h>
#import "PTPrefs.h"

@interface AVPictureInPictureController (PlainTubePrivate)
@property (nonatomic, assign) BOOL canStartAutomaticallyWhenEnteringBackground;
@end

static void PTAllowAutomaticPiP(id pipController) {
    AVPictureInPictureController *controller = [pipController valueForKey:@"_pictureInPictureController"];
    if (![controller isKindOfClass:AVPictureInPictureController.class]) return;
    controller.canStartPictureInPictureAutomaticallyFromInline = YES;
    if ([controller respondsToSelector:@selector(setCanStartAutomaticallyWhenEnteringBackground:)])
        controller.canStartAutomaticallyWhenEnteringBackground = YES;
}

// YouTube refuses PiP for live streams, so they are reported as regular videos
// only while it decides whether PiP is allowed.
static BOOL hideLivePlayback = NO;

%group PiP

%hook MLPIPController
- (void)activatePiPController {
    %orig;
    PTAllowAutomaticPiP(self);
}
%end

// Newer YouTube versions
%hook MLPIPControllerImpl
- (void)activatePiPController {
    %orig;
    PTAllowAutomaticPiP(self);
}
%end

%hook YTIIosMediaHotConfig
%new(B@:)
- (BOOL)enablePictureInPicture { return YES; }
%new(B@:)
- (BOOL)enablePipForNonPremiumUsers { return YES; }
%end

%hook YTHotConfig
- (BOOL)iosPlayerClientSharedConfigSkipPipToggleOnStateChange { return NO; }
- (BOOL)iosPlayerClientSharedConfigOffsetPipControllerTimeRangeWithSbdlCurrentTime { return NO; }
- (BOOL)iosPlayerClientSharedConfigDefaultOffPremiumPip { return NO; }
%end

%hook YTIPlayabilityStatus
- (BOOL)isPlayableInPictureInPicture { return YES; }
- (BOOL)hasPictureInPicture { return YES; }
%end

%hook YTSingleVideo
- (BOOL)isLivePlayback { return hideLivePlayback ? NO : %orig; }
%end

%hook YTPlayerPIPController
- (BOOL)canInvokePictureInPicture {
    hideLivePlayback = YES;
    BOOL allowed = %orig;
    hideLivePlayback = NO;
    return allowed;
}
- (BOOL)canEnablePictureInPicture {
    hideLivePlayback = YES;
    BOOL allowed = %orig;
    hideLivePlayback = NO;
    return allowed;
}
%end

%end

%ctor {
    if (PTEnabled(PTPiPKey)) {
        %init(PiP);
    }
}
