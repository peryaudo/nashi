// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class StringEntry: NSObject {
    @objc dynamic var value: NSString

    init(_ value: NSString) {
        self.value = value
        super.init()
    }
}

func probe_Foundation_SortDescriptor_compare_decoded_keyed_localized_standard(_ r: Recorder) {
    let options: String.CompareOptions = [.numeric, .caseInsensitive, .widthInsensitive, .forcedOrdering]
    let payload = #"{"comparison":{"rawValue":1,"stringComparator":{"isLocalized":true,"options":\#(options.rawValue),"order":true}},"keyString":"value","order":true}"#
    do {
        let descriptor = try JSONDecoder().decode(SortDescriptor<StringEntry>.self, from: Data(payload.utf8))
        let first = StringEntry(NSString(string: "alpha"))
        let second = StringEntry(NSString(string: "beta"))
        r.record("comparison", descriptor.compare(first, second).rawValue)
    } catch {
        r.record("decode_failed", true)
    }
}
