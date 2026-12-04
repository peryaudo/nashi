// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeBytes(_:length:), in another form than the public probe compile_NSCoder_encodeBytes_length.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeBytes_length_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let coder: NSCoder = archiver
    let f: (UnsafeRawPointer?, Int) -> Void = coder.encodeBytes(_:length:)
    _ = f
    r.record("compiled", true)
}
