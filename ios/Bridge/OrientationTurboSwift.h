#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
typedef void (^OTListener)(NSDictionary *event);
FOUNDATION_EXPORT void OTStartTracking(void);
FOUNDATION_EXPORT void OTStopTracking(void);
FOUNDATION_EXPORT NSString * OTCurrentOrientation(void);
FOUNDATION_EXPORT BOOL OTIsLocked(void);
FOUNDATION_EXPORT BOOL OTCanLock(void);
FOUNDATION_EXPORT void OTLockLandscape(NSString *direction);
FOUNDATION_EXPORT void OTLockPortrait(NSString * _Nullable direction);
FOUNDATION_EXPORT void OTUnlock(void);
FOUNDATION_EXPORT void OTSetOrientationListener(OTListener listener);
FOUNDATION_EXPORT void OTSetLockListener(OTListener listener);
NS_ASSUME_NONNULL_END
