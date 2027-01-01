#import <Foundation/Foundation.h>

// Feature switches. Except for the sponsor ones, they are read once at launch.
extern NSString *const PTBackgroundKey;
extern NSString *const PTPiPKey;
extern NSString *const PTAdsKey;
extern NSString *const PTPromosKey;
extern NSString *const PTHideCreateKey;
extern NSString *const PTSponsorKey;
extern NSString *const PTSponsorNoticeKey;

BOOL PTEnabled(NSString *key);
void PTSetEnabled(NSString *key, BOOL enabled);

// SponsorBlock category identifiers, in the order the settings page shows them.
NSArray<NSString *> *PTSponsorCategories(void);
NSString *PTSponsorCategoryKey(NSString *category);
NSString *PTSponsorCategoryTitle(NSString *category);
