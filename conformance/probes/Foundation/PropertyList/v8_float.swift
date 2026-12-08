// SPDX-License-Identifier: Apache-2.0
// V8: a number at an edge (NSNumber(value: Float(1.5))) in an array: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v8_float(_ r: Recorder) {
    let v: Any = [NSNumber(value: Float(1.5))] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
