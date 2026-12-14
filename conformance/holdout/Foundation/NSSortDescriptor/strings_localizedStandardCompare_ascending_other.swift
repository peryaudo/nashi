// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_strings_localizedStandardCompare_ascending_other(_ r: Recorder) {
    let values = NSArray(array: ["y", "y1", "Y", "part11", "part3", "i", "î"])
    let descriptor = NSSortDescriptor(key: "self", ascending: true, selector: NSSelectorFromString("localizedStandardCompare:"))
    r.record("order", values.sortedArray(using: [descriptor]).map { $0 as! String })
}
