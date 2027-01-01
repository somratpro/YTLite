#import "PTPrefs.h"

NSString *const PTBackgroundKey = @"PlainTube.background";
NSString *const PTPiPKey = @"PlainTube.pip";
NSString *const PTAdsKey = @"PlainTube.ads";
NSString *const PTPromosKey = @"PlainTube.promos";
NSString *const PTHideCreateKey = @"PlainTube.hideCreate";
NSString *const PTSponsorKey = @"PlainTube.sponsor";
NSString *const PTSponsorNoticeKey = @"PlainTube.sponsor.notice";

NSArray<NSString *> *PTSponsorCategories(void) {
    return @[@"sponsor", @"selfpromo", @"interaction", @"intro", @"outro"];
}

NSString *PTSponsorCategoryKey(NSString *category) {
    return [@"PlainTube.sponsor.category." stringByAppendingString:category];
}

NSString *PTSponsorCategoryTitle(NSString *category) {
    return @{
        @"sponsor": @"Sponsor",
        @"selfpromo": @"Self-promotion",
        @"interaction": @"Subscribe reminder",
        @"intro": @"Intro",
        @"outro": @"End cards and credits",
    }[category] ?: category;
}

// Registered lazily so the result doesn't depend on the order of the %ctor blocks.
static NSUserDefaults *PTDefaults(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        [NSUserDefaults.standardUserDefaults registerDefaults:@{
            PTBackgroundKey: @YES,
            PTPiPKey: @YES,
            PTAdsKey: @YES,
            PTPromosKey: @YES,
            PTHideCreateKey: @YES,
            PTSponsorKey: @YES,
            PTSponsorNoticeKey: @YES,
            PTSponsorCategoryKey(@"sponsor"): @YES,
            PTSponsorCategoryKey(@"selfpromo"): @YES,
            PTSponsorCategoryKey(@"interaction"): @YES,
        }];
    });
    return NSUserDefaults.standardUserDefaults;
}

BOOL PTEnabled(NSString *key) {
    return [PTDefaults() boolForKey:key];
}

void PTSetEnabled(NSString *key, BOOL enabled) {
    [PTDefaults() setBool:enabled forKey:key];
}
