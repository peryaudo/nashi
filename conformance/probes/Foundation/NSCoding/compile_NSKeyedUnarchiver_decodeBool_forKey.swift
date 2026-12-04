// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeBool(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeBool_forKey(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (String) -> Bool = NSKeyedUnarchiver.decodeBool(forKey:)
    _ = f
    r.record("compiled", true)
}
