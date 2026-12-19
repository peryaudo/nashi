// SPDX-License-Identifier: Apache-2.0
#import "Helpers.h"

@implementation GeometryValues
- (CGPoint)point:(CGPoint)value {
    return (CGPoint){value.y, value.x};
}
- (CGSize)size:(CGSize)value {
    return (CGSize){value.height, value.width};
}
- (CGVector)vector:(CGVector)value {
    return (CGVector){value.dy, value.dx};
}
- (CGRect)rect:(CGRect)value {
    return (CGRect){{value.origin.y, value.origin.x}, {value.size.height, value.size.width}};
}
- (CGRectEdge)edge:(CGRectEdge)value {
    return value == CGRectMinYEdge ? CGRectMaxXEdge : CGRectMinXEdge;
}
@end
