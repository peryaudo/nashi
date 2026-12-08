// SPDX-License-Identifier: Apache-2.0
// L1: dataFromPropertyList as binary on an array of a real and a date: the same bytes as data(fromPropertyList:).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_l1_obsolete_write_binary_other(_ r: Recorder) {
    let v: Any = [2.5, Date(timeIntervalSinceReferenceDate: 3)] as [Any]
    var desc: NSString? = nil
    let d = PropertyListSerialization.dataFromPropertyList(v, format: .binary, errorDescription: &desc)
    let direct = try? PropertyListSerialization.data(fromPropertyList: v, format: .binary, options: 0)
    r.record("is_nil", d == nil)
    r.record("equals_direct", d == direct)
    r.record("description_nil", desc == nil)
}
