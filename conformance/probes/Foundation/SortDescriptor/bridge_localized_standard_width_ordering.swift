// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Entry: NSObject {
    @objc dynamic var text: String

    init(_ text: String) {
        self.text = text
        super.init()
    }
}

func probe_Foundation_SortDescriptor_bridge_localized_standard_width_ordering(_ r: Recorder) {
    let source = NSSortDescriptor(key: "text", ascending: true, selector: NSSelectorFromString("localizedStandardCompare:"))
    if let descriptor = SortDescriptor(source, comparing: Entry.self) {
        r.record("fullwidth_vs_ascii", descriptor.compare(Entry("Ａ2"), Entry("A2")).rawValue)
    } else {
        r.record("conversion_failed", true)
    }
}
