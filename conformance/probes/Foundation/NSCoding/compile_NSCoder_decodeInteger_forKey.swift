// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeInteger(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeInteger_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Int = NSCoder.decodeInteger(forKey:)
    _ = f
    r.record("compiled", true)
}
