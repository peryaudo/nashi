// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class NumberEntry: NSObject {
    @objc dynamic var value: NSNumber

    init(_ value: NSNumber) {
        self.value = value
        super.init()
    }
}

func probe_Foundation_SortDescriptor_compare_decoded_keyed_number(_ r: Recorder) {
    let payload = #"{"comparison":{"rawValue":0},"keyString":"value","order":true}"#
    do {
        let descriptor = try JSONDecoder().decode(SortDescriptor<NumberEntry>.self, from: Data(payload.utf8))
        r.record("comparison", descriptor.compare(NumberEntry(NSNumber(value: 1)), NumberEntry(NSNumber(value: 2))).rawValue)
    } catch {
        r.record("decode_failed", true)
    }
}
