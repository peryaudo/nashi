// SPDX-License-Identifier: Apache-2.0
// Unspecified (N7): startIndex and bytes of the slice 10..<20 converted to NSData and back.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_round_trip_slice_start_index(_ r: Recorder) {
    let d = Data((0..<100).map { UInt8($0) })
    let e = (d[10..<20] as NSData) as Data
    r.record("startIndex", e.startIndex)
    r.record("bytes", Array(e))
}
