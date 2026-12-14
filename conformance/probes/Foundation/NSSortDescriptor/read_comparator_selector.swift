// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_read_comparator_selector(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "name", ascending: true, selector: NSSelectorFromString("caseInsensitiveCompare:"))
    r.record("comparison", descriptor.comparator("a" as NSString, "B" as NSString).rawValue)
}
