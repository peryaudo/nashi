// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.init(contentsOf:), reached by a call inside a closure.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_init_contentsOf_other(_ r: Recorder) {
    let f: (URL) -> NSMutableDictionary? = { NSMutableDictionary(contentsOf: $0) }
    _ = f
    r.record("compiled", true)
}
