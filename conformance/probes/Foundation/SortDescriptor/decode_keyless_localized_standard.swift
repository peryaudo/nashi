// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_decode_keyless_localized_standard(_ r: Recorder) {
    let options: String.CompareOptions = [.numeric, .caseInsensitive, .widthInsensitive, .forcedOrdering]
    let payload = #"{"comparison":{"rawValue":1,"stringComparator":{"isLocalized":true,"options":\#(options.rawValue),"order":true}},"order":true}"#
    let descriptor = try? JSONDecoder().decode(SortDescriptor<NSString>.self, from: Data(payload.utf8))
    r.record("decoded", descriptor != nil)
}
