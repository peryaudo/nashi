// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.containsValue(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_containsValue_forKey(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (String) -> Bool = NSKeyedUnarchiver.containsValue(forKey:)
    _ = f
    r.record("compiled", true)
}
