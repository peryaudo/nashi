// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.resolveClassMethod(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_resolveClassMethod(_ r: Recorder) {
    let f: (Selector) -> Bool = { NSObject.resolveClassMethod($0) }
    _ = f
    r.record("compiled", true)
}
