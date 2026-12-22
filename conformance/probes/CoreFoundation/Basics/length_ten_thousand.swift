// SPDX-License-Identifier: Apache-2.0
// U5: the length of 10,000 bytes.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_length_ten_thousand(_ r: Recorder) {
    func bytes(_ count: Int, _ seed: Int) -> Data {
        Data((0..<count).map { UInt8(truncatingIfNeeded: $0 &* 7 &+ seed) })
    }
    r.record("length", CFDataGetLength(bytes(10_000, 3) as CFData))
}
