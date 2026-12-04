// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.init(capacity:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_init_capacity(_ r: Recorder) {
    let f: (Int) -> NSMutableDictionary = NSMutableDictionary.init(capacity:)
    _ = f
    r.record("compiled", true)
}
