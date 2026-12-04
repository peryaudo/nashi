// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeBytes(withMinimumLength:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeBytes_withMinimumLength(_ r: Recorder) {
    let f: (NSCoder) -> (Int) -> UnsafeMutableRawPointer? = NSCoder.decodeBytes(withMinimumLength:)
    _ = f
    r.record("compiled", true)
}
