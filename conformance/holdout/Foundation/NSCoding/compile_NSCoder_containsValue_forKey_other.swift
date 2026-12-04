// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.containsValue(forKey:), in another form than the public probe compile_NSCoder_containsValue_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_containsValue_forKey_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let f: (String) -> Bool = archiver.containsValue(forKey:)
    _ = f
    r.record("compiled", true)
}
