// SPDX-License-Identifier: Apache-2.0
// L2: dataFromPropertyList on NSNull with a nil description pointer: nil, and the process goes on.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_l2_obsolete_write_nil_pointer(_ r: Recorder) {
    let d = PropertyListSerialization.dataFromPropertyList(NSNull(), format: .xml, errorDescription: nil)
    r.record("is_nil", d == nil)
    r.record("went_on", true)
}
