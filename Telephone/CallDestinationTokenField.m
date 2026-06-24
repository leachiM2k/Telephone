//
//  CallDestinationTokenField.m
//  Telephone

#import "CallDestinationTokenField.h"

@implementation CallDestinationTokenField {
    BOOL _isLayingOut;
    BOOL _hasDeferredIntrinsicContentSizeInvalidation;
}

- (void)layout {
    _isLayingOut = YES;
    [super layout];
    _isLayingOut = NO;

    if (_hasDeferredIntrinsicContentSizeInvalidation) {
        _hasDeferredIntrinsicContentSizeInvalidation = NO;
        __weak typeof(self) weakSelf = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf invalidateIntrinsicContentSize];
        });
    }
}

- (void)invalidateIntrinsicContentSize {
    // Invalidating while laying out would dirty the window's constraints in the
    // middle of the display cycle, which crashes on recent macOS. Defer it.
    if (_isLayingOut) {
        _hasDeferredIntrinsicContentSizeInvalidation = YES;
        return;
    }
    [super invalidateIntrinsicContentSize];
}

@end
