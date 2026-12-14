// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Entry: NSObject {
    @objc dynamic var key: Int

    init(key: Int) {
        self.key = key
        super.init()
    }
}

func probe_Foundation_SortDescriptor_compare_decoded_selector_object(_ r: Recorder) {
    let payload = #"{"comparison":{"rawValue":0},"keyString":"key","order":true}"#
    do {
        let descriptor = try JSONDecoder().decode(SortDescriptor<Entry>.self, from: Data(payload.utf8))
        r.record("comparison", descriptor.compare(Entry(key: 1), Entry(key: 2)).rawValue)
    } catch {
        r.record("decode_failed", true)
    }
}
