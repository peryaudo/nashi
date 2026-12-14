// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.initialize(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_initialize(_ r: Recorder) {
    let f: () -> Void = { NSObject.initialize() }
    _ = f
    r.record("compiled", true)
}
