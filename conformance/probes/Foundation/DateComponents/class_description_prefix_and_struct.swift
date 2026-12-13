// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_class_description_prefix_and_struct(_ r: Recorder) {
    let n = NSDateComponents()
    n.year = 2024; n.month = 3
    // The object description may carry an address; record only address-free facts.
    r.record("classPrefix", n.description.hasPrefix("<NSDateComponents: 0x"))
    r.record("classNonEmpty", !n.description.isEmpty)
    r.record("structDescription", DateComponents(year: 2024, month: 3).description)
}
