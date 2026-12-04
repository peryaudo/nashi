// SPDX-License-Identifier: Apache-2.0
// G2: as the public probe g2_deterministic, with an NSNumber of 12 under "n" and the XML format.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_g2_deterministic_other(_ r: Recorder) {
    func archive() -> Data {
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        archiver.outputFormat = .xml
        archiver.encode(NSNumber(value: 12), forKey: "n")
        archiver.finishEncoding()
        return archiver.encodedData
    }
    let first = archive()
    let second = archive()
    r.record("equal_bytes", first == second)
}
