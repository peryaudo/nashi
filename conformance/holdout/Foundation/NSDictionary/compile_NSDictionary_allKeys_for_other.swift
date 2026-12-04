// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.allKeys(for:), in another form than the public probe compile_NSDictionary_allKeys_for.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_allKeys_for_other(_ r: Recorder) {
    let f: (NSDictionary, Any) -> [Any] = { $0.allKeys(for: $1) }
    _ = f
    r.record("compiled", true)
}
