// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.allowedClasses, in another form than the public probe compile_NSCoder_allowedClasses.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_allowedClasses_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let value: Set<AnyHashable>? = archiver.allowedClasses
    _ = value
    r.record("compiled", true)
}
