// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encode(_:forKey:), in another form than the public probe compile_NSCoder_encode_forKey_Float.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encode_forKey_Float_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let coder: NSCoder = archiver
    let f: (Float, String) -> Void = coder.encode(_:forKey:)
    _ = f
    r.record("compiled", true)
}
