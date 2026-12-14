// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compare_decoded_keyless_localized_standard(_ r: Recorder) {
    let options: String.CompareOptions = [.numeric, .caseInsensitive, .widthInsensitive, .forcedOrdering]
    let payload = #"{"comparison":{"rawValue":1,"stringComparator":{"isLocalized":true,"options":\#(options.rawValue),"order":true}},"order":true}"#
    do {
        let descriptor = try JSONDecoder().decode(SortDescriptor<NSString>.self, from: Data(payload.utf8))
        let first = NSString(string: "alpha")
        let second = NSString(string: "beta")
        r.record("comparison", descriptor.compare(first, second).rawValue)
    } catch {
        r.record("decode_failed", true)
    }
}
