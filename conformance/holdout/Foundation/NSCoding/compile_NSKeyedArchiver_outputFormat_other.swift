// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.outputFormat, in another form than the public probe compile_NSKeyedArchiver_outputFormat.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_outputFormat_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.outputFormat = .binary
    let value: PropertyListSerialization.PropertyListFormat = archiver.outputFormat
    _ = value
    r.record("compiled", true)
}
