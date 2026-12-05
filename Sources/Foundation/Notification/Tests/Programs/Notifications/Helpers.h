// SPDX-License-Identifier: Apache-2.0
// The bridging header of the program Notifications: everything of Foundation comes through its one header.

#import <Foundation/Foundation.h>

// An object at each load of a weak reference to which the hook is called (manual.m).
@interface NTWeakLoadWitness : NSObject
@end

extern void (*_Nullable NTWeakLoadHook)(void);
