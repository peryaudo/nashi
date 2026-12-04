// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.value(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_value_forKey(_ r: Recorder) {
    let f: (NSDictionary) -> (String) -> Any? = NSDictionary.value(forKey:)
    _ = f
    r.record("compiled", true)
}
