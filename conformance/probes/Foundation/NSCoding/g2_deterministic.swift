// SPDX-License-Identifier: Apache-2.0
// G2: two archives of the same NSString made by two archivers with the same settings: equal bytes
// or not.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_g2_deterministic(_ r: Recorder) {
    func archive() -> Data {
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        archiver.encode(NSString(string: "same"), forKey: "s")
        archiver.finishEncoding()
        return archiver.encodedData
    }
    let first = archive()
    let second = archive()
    r.record("equal_bytes", first == second)
}
