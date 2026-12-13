// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_init(_ r: Recorder) {
    let f: () -> NSObject = NSObject.init
    _ = f
    r.record("compiled", true)
}
