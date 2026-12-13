// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.hashValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_hashValue(_ r: Recorder) {
    let f: (NSObject) -> Int = { $0.hashValue }
    _ = f
    r.record("compiled", true)
}
