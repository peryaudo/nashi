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

func probe_Foundation_SortDescriptor_properties_object_string(_ r: Recorder) {
    let descriptor = SortDescriptor(\Entry.text, comparator: .localized, order: .reverse)
    r.record("key_path_absent", descriptor.keyPath == nil)
    r.record("key_path_matches", descriptor.keyPath == \Entry.text)
    r.record("string_comparator_absent", descriptor.stringComparator == nil)
    r.record("localized_forward", descriptor.stringComparator == .localized)
}
