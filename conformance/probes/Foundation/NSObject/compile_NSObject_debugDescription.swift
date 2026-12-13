// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.debugDescription(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_debugDescription(_ r: Recorder) {
    let f: () -> String = { NSObject.debugDescription() }
    _ = f
    r.record("compiled", true)
}
