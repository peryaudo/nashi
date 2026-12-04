// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.systemVersion, in another form than the public probe compile_NSCoder_systemVersion.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_systemVersion_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let value: UInt32 = archiver.systemVersion
    _ = value
    r.record("compiled", true)
}
