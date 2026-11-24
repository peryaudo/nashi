// SPDX-License-Identifier: Apache-2.0
// The bytes around the first line break at 76 characters.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_data_line_length_76_line_feed(_ r: Recorder) {
    let d = Data((0..<60).map { UInt8($0) })
    let out = d.base64EncodedData(options: [.lineLength76Characters, .endLineWithLineFeed])
    r.record("count", out.count)
    r.record("around76", Array(out[74..<79]))
}
