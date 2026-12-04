// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeRootObject(_:), in another form than the public probe compile_NSCoder_encodeRootObject.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeRootObject_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let coder: NSCoder = archiver
    let f: (Any) -> Void = coder.encodeRootObject(_:)
    _ = f
    r.record("compiled", true)
}
