// Client for the public SponsorBlock API (https://sponsor.ajay.app).
// Segment data is licensed CC BY-NC-SA 4.0 by its contributors.
#import "PTSponsorClient.h"
#import "PTPrefs.h"
#import <CommonCrypto/CommonDigest.h>

@implementation PTSegment

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
    if (!(self = [super init])) return nil;
    if (![dictionary isKindOfClass:NSDictionary.class]) return nil;

    NSString *identifier = dictionary[@"UUID"];
    NSString *category = dictionary[@"category"];
    NSArray *range = dictionary[@"segment"];
    if (![identifier isKindOfClass:NSString.class] || ![category isKindOfClass:NSString.class]) return nil;
    if (![dictionary[@"actionType"] isEqual:@"skip"]) return nil;
    if (![range isKindOfClass:NSArray.class] || range.count != 2) return nil;
    for (id bound in range)
        if (![bound isKindOfClass:NSNumber.class]) return nil;

    _identifier = [identifier copy];
    _category = [category copy];
    _start = [range[0] doubleValue];
    _end = [range[1] doubleValue];
    return _start >= 0 && _end > _start ? self : nil;
}

@end

@implementation PTSponsorClient

// The server only ever sees the first 4 characters of the hash, which many videos share.
+ (NSString *)hashPrefixForVideo:(NSString *)videoID {
    NSData *data = [videoID dataUsingEncoding:NSUTF8StringEncoding];
    unsigned char digest[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(data.bytes, (CC_LONG)data.length, digest);
    return [NSString stringWithFormat:@"%02x%02x", digest[0], digest[1]];
}

+ (NSURL *)URLForVideo:(NSString *)videoID {
    NSData *categories = [NSJSONSerialization dataWithJSONObject:PTSponsorCategories() options:0 error:nil];
    NSURLComponents *components = [NSURLComponents componentsWithString:@"https://sponsor.ajay.app"];
    components.path = [@"/api/skipSegments/" stringByAppendingString:[self hashPrefixForVideo:videoID]];
    components.queryItems = @[
        [NSURLQueryItem queryItemWithName:@"categories" value:[[NSString alloc] initWithData:categories encoding:NSUTF8StringEncoding]],
    ];
    return components.URL;
}

+ (NSArray<PTSegment *> *)segmentsFromJSON:(NSData *)data videoID:(NSString *)videoID {
    NSArray *videos = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    if (![videos isKindOfClass:NSArray.class]) return nil;

    NSMutableArray<PTSegment *> *segments = [NSMutableArray array];
    for (NSDictionary *video in videos) {
        // The response holds every video that shares the hash prefix.
        if (![video isKindOfClass:NSDictionary.class] || ![video[@"videoID"] isEqual:videoID]) continue;
        if (![video[@"segments"] isKindOfClass:NSArray.class]) continue;
        for (NSDictionary *entry in video[@"segments"]) {
            PTSegment *segment = [[PTSegment alloc] initWithDictionary:entry];
            if (segment) [segments addObject:segment];
        }
    }
    return segments;
}

+ (void)segmentsForVideo:(NSString *)videoID completion:(void (^)(NSArray<PTSegment *> *))completion {
    static NSCache<NSString *, NSArray<PTSegment *> *> *cache;
    static NSURLSession *session;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        cache = [NSCache new];
        cache.countLimit = 100;
        // Ephemeral, so YouTube's cookies are never attached.
        NSURLSessionConfiguration *configuration = NSURLSessionConfiguration.ephemeralSessionConfiguration;
        configuration.timeoutIntervalForRequest = 10;
        configuration.HTTPAdditionalHeaders = @{@"User-Agent": @"PlainTube"};
        session = [NSURLSession sessionWithConfiguration:configuration];
    });

    NSArray<PTSegment *> *cached = [cache objectForKey:videoID];
    if (cached) {
        completion(cached);
        return;
    }

    [[session dataTaskWithURL:[self URLForVideo:videoID] completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSInteger status = [response isKindOfClass:NSHTTPURLResponse.class] ? ((NSHTTPURLResponse *)response).statusCode : 0;
        NSArray<PTSegment *> *segments = nil;
        if (status == 200) segments = [self segmentsFromJSON:data videoID:videoID];
        else if (status == 404) segments = @[]; // No segments for this prefix
        if (segments) [cache setObject:segments forKey:videoID];
        dispatch_async(dispatch_get_main_queue(), ^{ completion(segments); });
    }] resume];
}

@end
