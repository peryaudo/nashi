// SPDX-License-Identifier: Apache-2.0
// Interaction: base64EncodedData and base64EncodedString agree.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_data_matches_string(_ r: Recorder) {
    let d = Data((0..<100).map { UInt8($0) })
    let options: Data.Base64EncodingOptions = [.lineLength76Characters, .endLineWithCarriageReturn]
    r.record("same", d.base64EncodedData(options: options) == Data(d.base64EncodedString(options: options).utf8))
}
