// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.setDictionary(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_setDictionary(_ r: Recorder) {
    let f: (NSMutableDictionary) -> ([AnyHashable: Any]) -> Void = NSMutableDictionary.setDictionary(_:)
    _ = f
    r.record("compiled", true)
}
