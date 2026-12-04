// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.init(requiringSecureCoding:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_init_requiringSecureCoding(_ r: Recorder) {
    let f: (Bool) -> NSKeyedArchiver = NSKeyedArchiver.init(requiringSecureCoding:)
    _ = f
    r.record("compiled", true)
}
