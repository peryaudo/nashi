// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Entry: NSObject {
    @objc dynamic var key: Int = 0
    @objc dynamic var text: String = ""
    @objc dynamic var optionalText: String? = nil

    init(_ text: String = "", key: Int = 0) {
        self.text = text
        self.key = key
    }
}

func probe_Foundation_SortDescriptor_decode_descriptor_round_trip(_ r: Recorder) {
    let original = SortDescriptor(\Entry.key, order: .reverse)
    do {
        let data = try JSONEncoder().encode(original)
        let restored = try JSONDecoder().decode(SortDescriptor<Entry>.self, from: data)
        r.record("equal", restored == original)
        r.record("result", restored.compare(Entry(key: 1), Entry(key: 3)).rawValue)
    } catch {
        r.record("error", true)
    }
}
