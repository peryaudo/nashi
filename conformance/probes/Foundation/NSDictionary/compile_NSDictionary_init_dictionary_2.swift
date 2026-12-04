// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(dictionary:) taking NSDictionary: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_dictionary_2(_ r: Recorder) {
    let f: (NSDictionary) -> NSDictionary = NSDictionary.init(dictionary:)
    _ = f
    r.record("compiled", true)
}
