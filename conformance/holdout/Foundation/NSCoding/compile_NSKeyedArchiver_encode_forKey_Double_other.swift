// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.encode(_:forKey:), in another form than the public probe compile_NSKeyedArchiver_encode_forKey_Double.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_encode_forKey_Double_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let f: (Double, String) -> Void = archiver.encode(_:forKey:)
    _ = f
    r.record("compiled", true)
}
