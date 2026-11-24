// SPDX-License-Identifier: Apache-2.0
// Line-broken output decoded without the ignore option.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_round_trip_line_breaks_without_option(_ r: Recorder) {
    let d = Data((0..<100).map { UInt8($0) })
    let s = d.base64EncodedString(options: .lineLength64Characters)
    let back = Data(base64Encoded: s)
    r.record("isNil", back == nil)
    r.record("equal", back == d)
}
