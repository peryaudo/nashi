// SPDX-License-Identifier: Apache-2.0
// The bridging header of the program Notifications: everything of Foundation comes through its one header.

#import <Foundation/Foundation.h>

// Watch the live object on the calling thread, without retaining it. The hook runs after
// the runtime releases its lock (manual.m).
void NTWatchWeakLoads(id _Nullable witness, void (*_Nullable hook)(void));
