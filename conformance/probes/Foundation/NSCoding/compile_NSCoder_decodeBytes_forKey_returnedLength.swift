// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeBytes(forKey:returnedLength:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeBytes_forKey_returnedLength(_ r: Recorder) {
    let f: (NSCoder) -> (String, UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? = NSCoder.decodeBytes(forKey:returnedLength:)
    _ = f
    r.record("compiled", true)
}
