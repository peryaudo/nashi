// SPDX-License-Identifier: Apache-2.0
// U5: the length at 14 and 15 bytes.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_length_fourteen_and_fifteen(_ r: Recorder) {
    func bytes(_ count: Int, _ seed: Int) -> Data {
        Data((0..<count).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ seed) })
    }
    r.record("fourteen", CFDataGetLength(bytes(14, 1) as CFData))
    r.record("fifteen", CFDataGetLength(bytes(15, 1) as CFData))
}
