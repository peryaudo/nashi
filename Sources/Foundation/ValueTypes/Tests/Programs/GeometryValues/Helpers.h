// SPDX-License-Identifier: Apache-2.0
#import <Foundation/Foundation.h>
#import <CoreGraphics/CGGeometry.h>

@interface GeometryValues : NSObject
- (CGPoint)point:(CGPoint)value;
- (CGSize)size:(CGSize)value;
- (CGVector)vector:(CGVector)value;
- (CGRect)rect:(CGRect)value;
- (CGRectEdge)edge:(CGRectEdge)value;
@end
