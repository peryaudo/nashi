// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeFloat(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeFloat_forKey(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (String) -> Float = NSKeyedUnarchiver.decodeFloat(forKey:)
    _ = f
    r.record("compiled", true)
}
