// SPDX-License-Identifier: Apache-2.0
// A9: the archives of one NSString under one key from archivers with and without secure coding:
// equal bytes or not.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a9_secure_same_bytes(_ r: Recorder) {
    func archive(_ secure: Bool) -> Data {
        let archiver = NSKeyedArchiver(requiringSecureCoding: secure)
        archiver.encode(NSString(string: "same"), forKey: "s")
        archiver.finishEncoding()
        return archiver.encodedData
    }
    r.record("equal_bytes", archive(true) == archive(false))
}
