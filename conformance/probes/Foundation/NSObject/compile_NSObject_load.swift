// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.load(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_load(_ r: Recorder) {
    let f: () -> Void = { NSObject.load() }
    _ = f
    r.record("compiled", true)
}
