// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.removeObjects(forKeys:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_removeObjects_forKeys(_ r: Recorder) {
    let f: (NSMutableDictionary) -> ([Any]) -> Void = NSMutableDictionary.removeObjects(forKeys:)
    _ = f
    r.record("compiled", true)
}
