//
//  LeapSecond.h
//  Timeout
//
//  Created by Matthew Benedict on 2025/12/01.
//

#ifndef LeapSecond_h
#define LeapSecond_h

#import <Foundation/Foundation.h>

#ifdef __OBJC__
#define OBJC_CLASS(name) @class name
#else
#define OBJC_CLASS(name) typedef struct objc_object name
#endif

OBJC_CLASS(LeapSecond);

NS_ASSUME_NONNULL_BEGIN

#ifdef __OBJC__
@interface LeapSecond: NSObject {
    time_t date;
    int64_t value;
}

- (instancetype) initWithDate:(time_t)date value:(int64_t)value;
- (time_t) getDate;
- (int64_t) getValue;

+ (NSString *) getTZVersion;
+ (NSArray<LeapSecond *> *) getLeapSeconds;
@end
#endif

NS_ASSUME_NONNULL_END

#endif /* Leap_h */
