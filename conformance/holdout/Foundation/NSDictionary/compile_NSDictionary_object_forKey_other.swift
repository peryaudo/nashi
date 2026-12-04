// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.object(forKey:), in another form than the public probe compile_NSDictionary_object_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_object_forKey_other(_ r: Recorder) {
    let f: (NSDictionary, Any) -> Any? = { $0.object(forKey: $1) }
    _ = f
    r.record("compiled", true)
}
