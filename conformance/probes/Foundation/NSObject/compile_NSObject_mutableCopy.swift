// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.mutableCopy(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_mutableCopy(_ r: Recorder) {
    let f: (NSObject) -> () -> Any = NSObject.mutableCopy
    _ = f
    r.record("compiled", true)
}
