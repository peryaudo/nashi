// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeFloat(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeFloat_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Float = NSCoder.decodeFloat(forKey:)
    _ = f
    r.record("compiled", true)
}
