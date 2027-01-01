// Background playback, including with the screen locked.
// Hooks from YouTube-X by PoomSmart (MIT, see LICENSE).
#import "PTPrefs.h"

%group Background

%hook YTIPlayabilityStatus
- (BOOL)isPlayableInBackground { return YES; }
%end

%hook MLVideo
- (BOOL)playableInBackground { return YES; }
%end

%hook YTIBackgroundOfflineSettingCategoryEntryRenderer
%new(B@:)
- (BOOL)isBackgroundEnabled { return YES; }
%end

%end

%ctor {
    if (PTEnabled(PTBackgroundKey)) {
        %init(Background);
    }
}
