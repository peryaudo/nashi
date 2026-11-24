// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_dataRepresentation_round_trip_space(_ r: Recorder) {
    let bytes: [UInt8] = [104, 116, 116, 112, 58, 47, 47, 97, 47, 32, 98]
    let u = URL(dataRepresentation: Data(bytes), relativeTo: nil)
    r.record("isNil", u == nil)
    r.record("bytes", u.map { Array($0.dataRepresentation).map { Int($0) } })
}
