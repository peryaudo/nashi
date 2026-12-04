// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(dictionary:) taking [AnyHashable : Any]: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_dictionary(_ r: Recorder) {
    let f: ([AnyHashable: Any]) -> NSDictionary = NSDictionary.init(dictionary:)
    _ = f
    r.record("compiled", true)
}
