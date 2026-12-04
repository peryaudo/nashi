// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.encodeBytes(_:length:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_encodeBytes_length_forKey(_ r: Recorder) {
    let f: (NSKeyedArchiver) -> (UnsafePointer<UInt8>?, Int, String) -> Void = NSKeyedArchiver.encodeBytes(_:length:forKey:)
    _ = f
    r.record("compiled", true)
}
