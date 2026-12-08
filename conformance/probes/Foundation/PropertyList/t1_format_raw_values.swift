// SPDX-License-Identifier: Apache-2.0
// T1: the raw values of the three formats (the whole domain).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t1_format_raw_values(_ r: Recorder) {
    r.record("openStep", PropertyListSerialization.PropertyListFormat.openStep.rawValue)
    r.record("xml", PropertyListSerialization.PropertyListFormat.xml.rawValue)
    r.record("binary", PropertyListSerialization.PropertyListFormat.binary.rawValue)
}
