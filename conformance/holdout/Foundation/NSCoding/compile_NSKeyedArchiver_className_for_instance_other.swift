// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.className(for:), in another form than the public probe compile_NSKeyedArchiver_className_for_instance.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_className_for_instance_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let f: (AnyClass) -> String? = archiver.className(for:)
    _ = f
    r.record("compiled", true)
}
