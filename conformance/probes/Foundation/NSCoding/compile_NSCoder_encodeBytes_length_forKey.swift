// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeBytes(_:length:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeBytes_length_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (UnsafePointer<UInt8>?, Int, String) -> Void = NSCoder.encodeBytes(_:length:forKey:)
    _ = f
    r.record("compiled", true)
}
