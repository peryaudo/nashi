// SPDX-License-Identifier: Apache-2.0
// The bytes of the line ending inserted when only a line length is set.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_data_line_length_64(_ r: Recorder) {
    let d = Data((0..<60).map { UInt8($0) })
    let out = d.base64EncodedData(options: .lineLength64Characters)
    r.record("count", out.count)
    r.record("around64", Array(out[62..<68]))
}
