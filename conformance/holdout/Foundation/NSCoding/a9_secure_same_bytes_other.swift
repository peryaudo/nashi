// SPDX-License-Identifier: Apache-2.0
// A9: as the public probe a9_secure_same_bytes, with an NSNumber under "n".
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a9_secure_same_bytes_other(_ r: Recorder) {
    func archive(_ secure: Bool) -> Data {
        let archiver = NSKeyedArchiver(requiringSecureCoding: secure)
        archiver.encode(NSNumber(value: 9), forKey: "n")
        archiver.finishEncoding()
        return archiver.encodedData
    }
    r.record("equal_bytes", archive(true) == archive(false))
}
