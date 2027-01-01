// Skips sponsor segments inside videos, using SponsorBlock data.
#import <YouTubeHeader/GOOHUDManagerInternal.h>
#import <YouTubeHeader/YTHUDMessage.h>
#import <YouTubeHeader/YTPlayerViewController.h>
#import <YouTubeHeader/YTSingleVideoTime.h>
#import "PTPrefs.h"
#import "PTSkipTracker.h"

@interface YTPlayerViewController (PlainTube)
@property (nonatomic, strong) PTSkipTracker *pt_skipTracker;
@end

static void PTShowNotice(NSString *category) {
    if (!PTEnabled(PTSponsorNoticeKey)) return;
    NSString *text = [@"Skipped: " stringByAppendingString:PTSponsorCategoryTitle(category)];
    [[%c(GOOHUDManagerInternal) sharedInstance] showMessageMainThread:[%c(YTHUDMessage) messageWithText:text]];
}

static void PTTimeDidChange(YTPlayerViewController *player, YTSingleVideoTime *videoTime) {
    // Feed previews are ignored: they are short-lived and would cost a request each.
    if (!PTEnabled(PTSponsorKey) || player.isPlayingAd || player.isInlinePlaybackActive) return;

    NSString *videoID = player.contentVideoID;
    if (!videoID.length) return;

    PTSkipTracker *tracker = player.pt_skipTracker;
    if (![tracker.videoID isEqualToString:videoID]) {
        tracker = [[PTSkipTracker alloc] initWithVideoID:videoID];
        player.pt_skipTracker = tracker;
        [PTSponsorClient segmentsForVideo:videoID completion:^(NSArray<PTSegment *> *segments) {
            tracker.segments = segments;
        }];
        return;
    }

    double duration = player.currentVideoTotalMediaTime;
    PTSegment *segment = [tracker segmentToSkipAtTime:videoTime.time duration:duration isEnabled:^BOOL(NSString *category) {
        return PTEnabled(PTSponsorCategoryKey(category));
    }];
    if (!segment) return;

    [player seekToTime:duration > 0 ? MIN(segment.end, duration) : segment.end];
    PTShowNotice(segment.category);
}

%hook YTPlayerViewController

%property (nonatomic, strong) PTSkipTracker *pt_skipTracker;

// Which of these two is called depends on the YouTube version.
- (void)singleVideo:(id)video currentVideoTimeDidChange:(YTSingleVideoTime *)time {
    %orig;
    PTTimeDidChange(self, time);
}

- (void)potentiallyMutatedSingleVideo:(id)video currentVideoTimeDidChange:(YTSingleVideoTime *)time {
    %orig;
    PTTimeDidChange(self, time);
}

%end
