#import "PTSkipTracker.h"

@implementation PTSkipTracker {
    NSMutableSet<NSString *> *_skipped;
    double _lastTime;
}

- (instancetype)initWithVideoID:(NSString *)videoID {
    if (!(self = [super init])) return nil;
    _videoID = [videoID copy];
    _skipped = [NSMutableSet set];
    return self;
}

- (PTSegment *)segmentToSkipAtTime:(double)time duration:(double)duration isEnabled:(BOOL (^)(NSString *))isEnabled {
    // Jumping from the very end to the start means the video is looping.
    if (duration > 0 && _lastTime > duration - 2 && time < 2) [_skipped removeAllObjects];
    _lastTime = time;

    for (PTSegment *segment in _segments) {
        // Not worth a visible seek when it is about to end anyway.
        if (time < segment.start || time >= segment.end - 0.5) continue;
        if ([_skipped containsObject:segment.identifier] || !isEnabled(segment.category)) continue;
        [_skipped addObject:segment.identifier];
        return segment;
    }
    return nil;
}

@end
