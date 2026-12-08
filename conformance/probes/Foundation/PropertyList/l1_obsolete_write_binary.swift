// SPDX-License-Identifier: Apache-2.0
// L1: dataFromPropertyList(_:format:errorDescription:) as binary on valid input: the same bytes as data(fromPropertyList:), the description stays nil.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_l1_obsolete_write_binary(_ r: Recorder) {
    let v: Any = ["k": ["a", 1]] as [String: Any]
    var desc: NSString? = nil
    let d = PropertyListSerialization.dataFromPropertyList(v, format: .binary, errorDescription: &desc)
    let direct = try? PropertyListSerialization.data(fromPropertyList: v, format: .binary, options: 0)
    r.record("is_nil", d == nil)
    r.record("equals_direct", d == direct)
    r.record("description_nil", desc == nil)
}
