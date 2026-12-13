// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSelectorFromString(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_func_NSSelectorFromString(_ r: Recorder) {
    let f: (String) -> Selector = NSSelectorFromString
    _ = f
    r.record("compiled", true)
}
