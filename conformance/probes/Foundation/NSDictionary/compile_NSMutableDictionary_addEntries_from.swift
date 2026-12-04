// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.addEntries(from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_addEntries_from(_ r: Recorder) {
    let f: (NSMutableDictionary) -> ([AnyHashable: Any]) -> Void = NSMutableDictionary.addEntries(from:)
    _ = f
    r.record("compiled", true)
}
