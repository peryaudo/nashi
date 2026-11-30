// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the program ValueTypes: the bridging header of main.swift and
// the header of box.m.

#import <Foundation/Foundation.h>

// A class of the Objective-C layer, written in Objective-C, that keeps a string.
@interface FVBox : NSObject
@property (nonatomic, strong, nullable) NSString *text;
- (NSUInteger)textLength;
@end
