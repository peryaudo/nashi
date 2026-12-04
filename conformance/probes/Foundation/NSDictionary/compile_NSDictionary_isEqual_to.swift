// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.isEqual(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_isEqual_to(_ r: Recorder) {
    let f: (NSDictionary) -> ([AnyHashable: Any]) -> Bool = NSDictionary.isEqual(to:)
    _ = f
    r.record("compiled", true)
}
