#import "PTSponsorClient.h"

// Decides when to skip within a single video. Holds no reference to the player.
@interface PTSkipTracker : NSObject
@property (nonatomic, copy, readonly) NSString *videoID;
@property (nonatomic, copy) NSArray<PTSegment *> *segments;
- (instancetype)initWithVideoID:(NSString *)videoID;
// The segment to skip now, or nil. Each segment is returned once per playthrough,
// so rewinding into a skipped segment plays it.
- (PTSegment *)segmentToSkipAtTime:(double)time duration:(double)duration isEnabled:(BOOL (^)(NSString *category))isEnabled;
@end
