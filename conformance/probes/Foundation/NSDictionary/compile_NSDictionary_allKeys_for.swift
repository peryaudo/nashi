// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.allKeys(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_allKeys_for(_ r: Recorder) {
    let f: (NSDictionary) -> (Any) -> [Any] = NSDictionary.allKeys(for:)
    _ = f
    r.record("compiled", true)
}
