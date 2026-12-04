// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeData(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeData(_ r: Recorder) {
    let f: (NSCoder) -> () -> Data? = NSCoder.decodeData
    _ = f
    r.record("compiled", true)
}
