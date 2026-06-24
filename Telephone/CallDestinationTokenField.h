//
//  CallDestinationTokenField.h
//  Telephone

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

// NSTokenField that defers intrinsic content size invalidation requested while
// the field is laying out.
//
// On macOS Sonoma and later, committing the field editor (-_validateEditing:)
// during the window's layout/display cycle can invalidate the field's intrinsic
// content size. That propagates a constraint-update request back up to the
// window in the middle of the cycle, where AppKit raises an exception. Recent
// macOS turns that previously-swallowed exception into a hard crash (it surfaces
// from -[NSApplication _crashOnException:]). This happens, for example, when a
// new outgoing call is placed from the call destination token field.
//
// Coalescing the invalidation to the next run loop iteration breaks the
// re-entrancy while keeping the field correctly sized.
@interface CallDestinationTokenField : NSTokenField

@end

NS_ASSUME_NONNULL_END
