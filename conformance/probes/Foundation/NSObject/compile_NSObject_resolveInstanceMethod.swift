// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.resolveInstanceMethod(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_resolveInstanceMethod(_ r: Recorder) {
    let f: (Selector) -> Bool = { NSObject.resolveInstanceMethod($0) }
    _ = f
    r.record("compiled", true)
}
