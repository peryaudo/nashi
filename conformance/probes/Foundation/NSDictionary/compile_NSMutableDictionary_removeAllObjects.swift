// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.removeAllObjects(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_removeAllObjects(_ r: Recorder) {
    let f: (NSMutableDictionary) -> () -> Void = NSMutableDictionary.removeAllObjects
    _ = f
    r.record("compiled", true)
}
