// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeBytes(forKey:returnedLength:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeBytes_forKey_returnedLength(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (String, UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? = NSKeyedUnarchiver.decodeBytes(forKey:returnedLength:)
    _ = f
    r.record("compiled", true)
}
