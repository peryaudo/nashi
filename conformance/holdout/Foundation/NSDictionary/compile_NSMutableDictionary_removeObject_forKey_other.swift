// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.removeObject(forKey:), in another form than the public probe compile_NSMutableDictionary_removeObject_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_removeObject_forKey_other(_ r: Recorder) {
    let f: (NSMutableDictionary, Any) -> Void = { $0.removeObject(forKey: $1) }
    _ = f
    r.record("compiled", true)
}
