// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeDouble(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeDouble_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Double = NSCoder.decodeDouble(forKey:)
    _ = f
    r.record("compiled", true)
}
