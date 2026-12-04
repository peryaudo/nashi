// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.object(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_object_forKey(_ r: Recorder) {
    let f: (NSDictionary) -> (Any) -> Any? = NSDictionary.object(forKey:)
    _ = f
    r.record("compiled", true)
}
