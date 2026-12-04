// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver:Sendable, in another form than the public probe compile_NSKeyedArchiver_conforms_sendable.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_conforms_sendable_other(_ r: Recorder) {
    func require<T: Sendable>(_ value: T) -> Bool { true }
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    r.record("conforms", require(archiver))
}
