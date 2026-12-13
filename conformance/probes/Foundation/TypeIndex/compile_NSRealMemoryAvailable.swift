// SPDX-License-Identifier: Apache-2.0
// Runtime-presence probe of NSRealMemoryAvailable(): the function is unavailable to iOS code, so the
// name cannot be written; records whether the symbol resolves in the process.
import Foundation
import ProbeKit
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

func probe_Foundation_TypeIndex_compile_NSRealMemoryAvailable(_ r: Recorder) {
    let handle = dlopen(nil, RTLD_NOW)
    r.record("symbolPresent", dlsym(handle, "NSRealMemoryAvailable") != nil)
}
