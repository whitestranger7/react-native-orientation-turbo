#import "OrientationTurboSwift.h"

// Keep Swift module imports in Objective-C. The RN C++ headers in the
// TurboModule must be compiled without Clang C++ modules.
@import OrientationTurbo;

void OTStartTracking(void) {
  [[OrientationTurboImpl shared] startOrientationTracking];
}

void OTStopTracking(void) {
  [[OrientationTurboImpl shared] stopOrientationTracking];
}

NSString * OTCurrentOrientation(void) {
  return [[OrientationTurboImpl shared] getCurrentOrientation];
}

BOOL OTIsLocked(void) {
  return [[OrientationTurboImpl shared] isLocked];
}

BOOL OTCanLock(void) {
  return [[OrientationTurboImpl shared] canLockOrientation];
}

void OTLockLandscape(NSString *direction) {
  [[OrientationTurboImpl shared] lockToLandscape:direction];
}

void OTLockPortrait(NSString * _Nullable direction) {
  [[OrientationTurboImpl shared] lockToPortrait:direction];
}

void OTUnlock(void) {
  [[OrientationTurboImpl shared] unlockAllOrientations];
}

void OTSetOrientationListener(OTListener listener) {
  [[OrientationTurboImpl shared] setOnOrientationChange:listener];
}

void OTSetLockListener(OTListener listener) {
  [[OrientationTurboImpl shared] setOnLockOrientationChange:listener];
}
