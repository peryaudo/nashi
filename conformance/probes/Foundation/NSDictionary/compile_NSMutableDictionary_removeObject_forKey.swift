// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.removeObject(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_removeObject_forKey(_ r: Recorder) {
    let f: (NSMutableDictionary) -> (Any) -> Void = NSMutableDictionary.removeObject(forKey:)
    _ = f
    r.record("compiled", true)
}
