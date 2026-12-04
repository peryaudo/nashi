// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.setValue(_:forKey:), in another form than the public probe compile_NSMutableDictionary_setValue_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_setValue_forKey_other(_ r: Recorder) {
    let f: (NSMutableDictionary, String) -> Void = { $0.setValue(nil, forKey: $1) }
    _ = f
    r.record("compiled", true)
}
