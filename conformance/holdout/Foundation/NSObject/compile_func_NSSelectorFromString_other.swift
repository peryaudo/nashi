// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSelectorFromString(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_func_NSSelectorFromString_other(_ r: Recorder) {
    let s: Selector = NSSelectorFromString("a:")
    _ = s
    r.record("compiled", true)
}
