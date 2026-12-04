// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.allValues: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_allValues(_ r: Recorder) {
    let f: (NSDictionary) -> [Any] = { $0.allValues }
    _ = f
    r.record("compiled", true)
}
