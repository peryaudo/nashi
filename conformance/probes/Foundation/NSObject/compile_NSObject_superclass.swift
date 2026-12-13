// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.superclass(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_superclass(_ r: Recorder) {
    let f: () -> AnyClass? = { NSObject.superclass() }
    _ = f
    r.record("compiled", true)
}
