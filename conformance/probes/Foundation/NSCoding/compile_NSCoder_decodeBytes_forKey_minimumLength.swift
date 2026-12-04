// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeBytes(forKey:minimumLength:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeBytes_forKey_minimumLength(_ r: Recorder) {
    let f: (NSCoder) -> (String, Int) -> UnsafePointer<UInt8>? = NSCoder.decodeBytes(forKey:minimumLength:)
    _ = f
    r.record("compiled", true)
}
