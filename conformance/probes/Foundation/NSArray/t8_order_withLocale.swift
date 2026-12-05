// SPDX-License-Identifier: Apache-2.0
// T8: which letter description(withLocale: nil) shows for elements answering D, D and L, D, L and I.
import Foundation
import ProbeKit

/// Three objects of the probe's own: one with description only, one adding description(withLocale:), one adding description(withLocale:indent:).
private class OnlyD: NSObject {
    override var description: String { "D" }
}

private class WithL: NSObject {
    override var description: String { "D" }
    @objc func description(withLocale locale: Any?) -> String { "L" }
}

private class WithI: NSObject {
    override var description: String { "D" }
    @objc func description(withLocale locale: Any?) -> String { "L" }
    @objc func description(withLocale locale: Any?, indent level: Int) -> String { "I" }
}

func probe_Foundation_NSArray_t8_order_withLocale(_ r: Recorder) {
    let objects: [NSObject] = [OnlyD(), WithL(), WithI()]
    let shown = objects.map { o -> String in
        let s = NSArray(object: o).description(withLocale: nil)
        return s.contains("I") ? "I" : (s.contains("L") ? "L" : (s.contains("D") ? "D" : "?"))
    }
    r.record("letters", shown)
}
