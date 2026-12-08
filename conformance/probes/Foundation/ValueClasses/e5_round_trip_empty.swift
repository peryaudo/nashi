// SPDX-License-Identifier: Apache-2.0
// E5: the Base64 text of the empty object decoded by both forms.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_e5_round_trip_empty(_ r: Recorder) {
    let text = NSData().base64EncodedString()
    r.record("string_form", NSData(base64Encoded: text, options: []).map { $0.length })
    r.record("data_form", NSData(base64Encoded: Data(text.utf8), options: []).map { $0.length })
}
