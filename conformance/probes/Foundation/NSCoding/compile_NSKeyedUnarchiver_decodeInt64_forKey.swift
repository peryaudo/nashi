// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeInt64(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeInt64_forKey(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (String) -> Int64 = NSKeyedUnarchiver.decodeInt64(forKey:)
    _ = f
    r.record("compiled", true)
}
