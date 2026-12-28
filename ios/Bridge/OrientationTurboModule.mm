#import "OrientationTurboModule.h"

#import "OrientationTurboSwift.h"

@implementation OrientationTurboModule
RCT_EXPORT_MODULE(OrientationTurbo)

+ (BOOL)requiresMainQueueSetup {
  return YES;
}

- (instancetype)init {
  self = [super init];
  if (self) {
    (void)OTCurrentOrientation();
    __weak __typeof(self) weakSelf = self;
    OTSetOrientationListener(^(NSDictionary *event) {
      [weakSelf emitOnOrientationChange:event];
    });
    OTSetLockListener(^(NSDictionary *event) {
      [weakSelf emitOnLockOrientationChange:event];
    });
  }
  return self;
}

- (void)invalidate {
  OTStopTracking();
}

- (void)startOrientationTracking {
  OTStartTracking();
}

- (void)stopOrientationTracking {
  OTStopTracking();
}

- (nonnull NSString *)getCurrentOrientation {
  return OTCurrentOrientation();
}

- (nonnull NSNumber *)isLocked {
  BOOL locked = OTIsLocked();
  return @(locked);
}

- (nonnull NSNumber *)canLockOrientation {
  return @(OTCanLock());
}

- (void)lockToLandscape:(nonnull NSString *)direction {
  OTLockLandscape(direction);
}

- (void)lockToPortrait {
  OTLockPortrait(nil);
}

- (void)lockToPortrait:(NSString *)direction {
  OTLockPortrait(direction);
}

- (void)unlockAllOrientations {
  OTUnlock();
}

- (NSDictionary * _Nullable)getDeviceAutoRotateStatus {
  return nil;
}


- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
(const facebook::react::ObjCTurboModule::InitParams &)params
{
  return std::make_shared<facebook::react::NativeOrientationTurboSpecJSI>(params);
}

@end
