// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_class_description_of_components(_ r: Recorder) {
    let n = NSDateComponents()
    n.year = 2024; n.month = 3
    r.record("description", n.description)
    r.record("structDescription", DateComponents(year: 2024, month: 3).description)
}
