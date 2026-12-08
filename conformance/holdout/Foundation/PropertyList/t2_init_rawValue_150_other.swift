// SPDX-License-Identifier: Apache-2.0
// T2: PropertyListFormat(rawValue: 150): nil or which case.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t2_init_rawValue_150_other(_ r: Recorder) {
    let f = PropertyListSerialization.PropertyListFormat(rawValue: 150)
    r.record("is_nil", f == nil)
    r.record("raw_back", f?.rawValue)
    r.record("is_openStep", f == .openStep)
    r.record("is_xml", f == .xml)
    r.record("is_binary", f == .binary)
}
