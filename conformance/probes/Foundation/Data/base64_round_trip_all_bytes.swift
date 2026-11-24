// SPDX-License-Identifier: Apache-2.0
// Interaction: all 256 byte values survive encoding and decoding.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_round_trip_all_bytes(_ r: Recorder) {
    let d = Data((0...255).map { UInt8($0) })
    let back = Data(base64Encoded: d.base64EncodedString())
    r.record("equal", back == d)
}
