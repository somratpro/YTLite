// The PlainTube page in YouTube's own settings.
#import <YouTubeHeader/YTSettingsGroupData.h>
#import <YouTubeHeader/YTSettingsSectionItem.h>
#import <YouTubeHeader/YTSettingsSectionItemManager.h>
#import <YouTubeHeader/YTSettingsViewController.h>
#import "PTPrefs.h"

static const NSInteger PTSection = 'pltb';

@interface YTSettingsSectionItemManager (PlainTube)
- (void)pt_updateSection;
@end

static YTSettingsSectionItem *PTSwitch(NSString *title, NSString *description, NSString *key) {
    return [%c(YTSettingsSectionItem) switchItemWithTitle:title
        titleDescription:description
        accessibilityIdentifier:nil
        switchOn:PTEnabled(key)
        switchBlock:^BOOL(YTSettingsCell *cell, BOOL enabled) {
            PTSetEnabled(key, enabled);
            return YES;
        }
        settingItemId:0];
}

%hook YTAppSettingsPresentationData

+ (NSArray<NSNumber *> *)settingsCategoryOrder {
    NSArray<NSNumber *> *order = %orig;
    NSUInteger general = [order indexOfObject:@1];
    if (general == NSNotFound) return order;
    NSMutableArray<NSNumber *> *newOrder = [order mutableCopy];
    [newOrder insertObject:@(PTSection) atIndex:general + 1];
    return newOrder;
}

%end

// Newer YouTube versions, where settings are grouped
%hook YTSettingsGroupData

- (NSArray<NSNumber *> *)orderedCategories {
    NSArray<NSNumber *> *categories = %orig;
    if (self.type != 1 || [categories containsObject:@(PTSection)]) return categories;
    return [@[@(PTSection)] arrayByAddingObjectsFromArray:categories];
}

%end

%hook YTSettingsSectionItemManager

%new(v@:)
- (void)pt_updateSection {
    NSMutableArray<YTSettingsSectionItem *> *items = [@[
        PTSwitch(@"Background playback", @"Keep playing when the screen is off or another app is open. Restart YouTube to apply.", PTBackgroundKey),
        PTSwitch(@"Picture in Picture", @"Float the video when you leave the app. Turn off for audio only. Restart YouTube to apply.", PTPiPKey),
        PTSwitch(@"Block ads", @"Remove ads from videos, Shorts, search and the feed. Restart YouTube to apply.", PTAdsKey),
        PTSwitch(@"Hide pop-ups", @"Remove Premium offers and surveys. Restart YouTube to apply.", PTPromosKey),
        PTSwitch(@"Hide the create button", @"Remove the plus button from the tab bar. Restart YouTube to apply.", PTHideCreateKey),
        PTSwitch(@"Skip segments", @"Skip the parts selected below, using SponsorBlock data.", PTSponsorKey),
    ] mutableCopy];
    for (NSString *category in PTSponsorCategories())
        [items addObject:PTSwitch([@"Skip: " stringByAppendingString:PTSponsorCategoryTitle(category)], nil, PTSponsorCategoryKey(category))];
    [items addObject:PTSwitch(@"Show a notice after skipping", nil, PTSponsorNoticeKey)];

    YTSettingsViewController *controller = [self valueForKey:@"_dataDelegate"];
    if ([controller respondsToSelector:@selector(setSectionItems:forCategory:title:icon:titleDescription:headerHidden:)]) {
        YTIIcon *icon = [%c(YTIIcon) new];
        icon.iconType = YT_SETTINGS;
        [controller setSectionItems:items forCategory:PTSection title:@"PlainTube" icon:icon titleDescription:nil headerHidden:NO];
    } else {
        [controller setSectionItems:items forCategory:PTSection title:@"PlainTube" titleDescription:nil headerHidden:NO];
    }
}

- (void)updateSectionForCategory:(NSUInteger)category withEntry:(id)entry {
    if (category == PTSection) {
        [self pt_updateSection];
        return;
    }
    %orig;
}

%end
