// SPDX-License-Identifier: Apache-2.0
// Unspecified (N17): the value of NSData.hash for fixed short contents.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_hash_value_small(_ r: Recorder) {
    let empty = NSData()
    let three = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let fourteen = NSData(bytes: (1...14).map { UInt8($0) }, length: 14)
    withExtendedLifetime((empty, three, fourteen)) {
        r.record("empty", empty.hash)
        r.record("three", three.hash)
        r.record("fourteen", fourteen.hash)
    }
}
