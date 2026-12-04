// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.value(forKey:), in another form than the public probe compile_NSDictionary_value_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_value_forKey_other(_ r: Recorder) {
    let f: (NSDictionary, String) -> Any? = { $0.value(forKey: $1) }
    _ = f
    r.record("compiled", true)
}
