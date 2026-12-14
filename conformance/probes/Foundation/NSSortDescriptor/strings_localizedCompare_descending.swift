// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_strings_localizedCompare_descending(_ r: Recorder) {
    let values = NSArray(array: ["b", "a", "B", "A", "file10", "file2", "é", "e"])
    let descriptor = NSSortDescriptor(key: "self", ascending: false, selector: NSSelectorFromString("localizedCompare:"))
    r.record("order", values.sortedArray(using: [descriptor]).map { $0 as! String })
}
