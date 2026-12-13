// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSStringFromSelector(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_func_NSStringFromSelector(_ r: Recorder) {
    let f: (Selector) -> String = NSStringFromSelector
    _ = f
    r.record("compiled", true)
}
