// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_ns_description_string(_ r: Recorder) {
    let n = NSDateComponents()
    n.year = 2024; n.month = 3; n.day = 10
    r.record("description", n.description)
    r.record("empty", NSDateComponents().description)
}
