// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeDouble(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeDouble_forKey(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (String) -> Double = NSKeyedUnarchiver.decodeDouble(forKey:)
    _ = f
    r.record("compiled", true)
}
