// SPDX-License-Identifier: Apache-2.0

#import <Foundation/Foundation.h>

BOOL FRInspectBlock(BOOL capturing, void (^ _Nonnull inspect)(Class _Nonnull, NSObject * _Nonnull));

void FRCheckBlockIMPs(void (^ _Nonnull check)(BOOL, const char * _Nonnull));
