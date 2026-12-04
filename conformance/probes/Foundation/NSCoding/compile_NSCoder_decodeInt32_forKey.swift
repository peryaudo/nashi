// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeInt32(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeInt32_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Int32 = NSCoder.decodeInt32(forKey:)
    _ = f
    r.record("compiled", true)
}
