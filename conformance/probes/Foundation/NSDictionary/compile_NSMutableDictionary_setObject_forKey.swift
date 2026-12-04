// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.setObject(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_setObject_forKey(_ r: Recorder) {
    let f: (NSMutableDictionary) -> (Any, any NSCopying) -> Void = NSMutableDictionary.setObject(_:forKey:)
    _ = f
    r.record("compiled", true)
}
