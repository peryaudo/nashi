// SPDX-License-Identifier: Apache-2.0
// Interaction: line-broken output decodes with .ignoreUnknownCharacters.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_round_trip_line_breaks_ignore_unknown(_ r: Recorder) {
    let d = Data((0..<100).map { UInt8($0) })
    let s = d.base64EncodedString(options: .lineLength64Characters)
    let back = Data(base64Encoded: s, options: .ignoreUnknownCharacters)
    r.record("equal", back == d)
}
