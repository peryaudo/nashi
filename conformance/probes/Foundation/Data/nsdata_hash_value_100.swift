// SPDX-License-Identifier: Apache-2.0
// Unspecified (N17): the value of NSData.hash for the 100 bytes 0 to 99, and of an
// NSMutableData of the same bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_hash_value_100(_ r: Recorder) {
    let bytes = (0..<100).map { UInt8($0) }
    let a = NSData(bytes: bytes, length: 100)
    let m = NSMutableData(bytes: bytes, length: 100)
    withExtendedLifetime((a, m)) {
        r.record("nsdata", a.hash)
        r.record("nsmutabledata", m.hash)
    }
}
