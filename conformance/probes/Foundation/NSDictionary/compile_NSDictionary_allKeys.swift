// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.allKeys: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_allKeys(_ r: Recorder) {
    let f: (NSDictionary) -> [Any] = { $0.allKeys }
    _ = f
    r.record("compiled", true)
}
