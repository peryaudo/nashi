// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeInt64(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeInt64_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Int64 = NSCoder.decodeInt64(forKey:)
    _ = f
    r.record("compiled", true)
}
