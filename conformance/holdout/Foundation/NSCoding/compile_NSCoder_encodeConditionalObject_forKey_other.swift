// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeConditionalObject(_:forKey:), in another form than the public probe compile_NSCoder_encodeConditionalObject_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeConditionalObject_forKey_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let coder: NSCoder = archiver
    let f: (Any?, String) -> Void = coder.encodeConditionalObject(_:forKey:)
    _ = f
    r.record("compiled", true)
}
