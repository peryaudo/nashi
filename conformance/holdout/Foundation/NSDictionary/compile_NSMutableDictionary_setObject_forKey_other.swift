// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.setObject(_:forKey:), in another form than the public probe compile_NSMutableDictionary_setObject_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_setObject_forKey_other(_ r: Recorder) {
    let f: (NSMutableDictionary, Any, any NSCopying) -> Void = { $0.setObject($1, forKey: $2) }
    _ = f
    r.record("compiled", true)
}
