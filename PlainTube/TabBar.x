// Removes the create (+) button from the tab bar.
#import <YouTubeHeader/YTIPivotBarRenderer.h>
#import "PTPrefs.h"

static NSString *const PTCreateTab = @"FEuploads";

%group HideCreate

%hook YTPivotBarView

- (void)setRenderer:(YTIPivotBarRenderer *)renderer {
    // Edited in place, because the tab bar controller uses the same object to match taps to tabs.
    NSMutableArray<YTIPivotBarSupportedRenderers *> *items = renderer.itemsArray;
    [items removeObjectsAtIndexes:[items indexesOfObjectsPassingTest:^BOOL(YTIPivotBarSupportedRenderers *item, NSUInteger index, BOOL *stop) {
        return [item.pivotBarIconOnlyItemRenderer.pivotIdentifier isEqualToString:PTCreateTab]
            || [item.pivotBarItemRenderer.pivotIdentifier isEqualToString:PTCreateTab];
    }]];
    %orig;
}

%end

%end

%ctor {
    if (PTEnabled(PTHideCreateKey)) {
        %init(HideCreate);
    }
}
