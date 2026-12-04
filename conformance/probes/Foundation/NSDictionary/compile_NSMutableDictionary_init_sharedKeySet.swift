// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.init(sharedKeySet:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_init_sharedKeySet(_ r: Recorder) {
    let f: (Any) -> NSMutableDictionary = NSMutableDictionary.init(sharedKeySet:)
    _ = f
    r.record("compiled", true)
}
