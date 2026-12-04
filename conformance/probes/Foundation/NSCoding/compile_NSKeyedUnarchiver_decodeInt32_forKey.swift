// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeInt32(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeInt32_forKey(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (String) -> Int32 = NSKeyedUnarchiver.decodeInt32(forKey:)
    _ = f
    r.record("compiled", true)
}
