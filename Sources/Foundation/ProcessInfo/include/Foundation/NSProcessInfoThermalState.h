// SPDX-License-Identifier: Apache-2.0
// Thermal state cases and raw values from docs/spec/Foundation/ProcessInfo.md (T1).

#ifndef NASHI_NSPROCESSINFOTHERMALSTATE_H
#define NASHI_NSPROCESSINFOTHERMALSTATE_H

#include <Foundation/NSObject.h>

typedef enum __attribute__((enum_extensibility(open), swift_private))
    NSProcessInfoThermalState : NSInteger NSProcessInfoThermalState;
enum NSProcessInfoThermalState : NSInteger {
    NSProcessInfoThermalStateNominal __attribute__((swift_name("nominal"))) = 0,
    NSProcessInfoThermalStateFair __attribute__((swift_name("fair"))) = 1,
    NSProcessInfoThermalStateSerious __attribute__((swift_name("serious"))) = 2,
    NSProcessInfoThermalStateCritical __attribute__((swift_name("critical"))) = 3,
};

#endif
