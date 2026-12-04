// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeBytes(withReturnedLength:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeBytes_withReturnedLength(_ r: Recorder) {
    let f: (NSCoder) -> (UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? = NSCoder.decodeBytes(withReturnedLength:)
    _ = f
    r.record("compiled", true)
}
