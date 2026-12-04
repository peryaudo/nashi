// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.description: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_description(_ r: Recorder) {
    let f: (NSDictionary) -> String = { $0.description }
    _ = f
    r.record("compiled", true)
}
