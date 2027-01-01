#import <Foundation/Foundation.h>

@interface PTSegment : NSObject
@property (nonatomic, copy, readonly) NSString *identifier;
@property (nonatomic, copy, readonly) NSString *category;
@property (nonatomic, readonly) double start;
@property (nonatomic, readonly) double end;
@end

@interface PTSponsorClient : NSObject
// Calls back on the main queue, with an empty array when there is nothing to skip
// and nil when the request failed.
+ (void)segmentsForVideo:(NSString *)videoID completion:(void (^)(NSArray<PTSegment *> *segments))completion;
// Exposed separately so that it can be tested without the network.
+ (NSArray<PTSegment *> *)segmentsFromJSON:(NSData *)data videoID:(NSString *)videoID;
@end
