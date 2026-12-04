// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.init(requiringSecureCoding:), in another form than the public probe compile_NSKeyedArchiver_init_requiringSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_init_requiringSecureCoding_other(_ r: Recorder) {
    let f: (Bool) -> NSCoder = NSKeyedArchiver.init(requiringSecureCoding:)
    _ = f
    r.record("compiled", true)
}
