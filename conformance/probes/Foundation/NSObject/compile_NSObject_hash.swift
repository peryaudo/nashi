// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.hash(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_hash(_ r: Recorder) {
    let f: () -> Int = { NSObject.hash() }
    _ = f
    r.record("compiled", true)
}
