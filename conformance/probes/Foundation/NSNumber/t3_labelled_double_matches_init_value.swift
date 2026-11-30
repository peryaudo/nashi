// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t3_labelled_double_matches_init_value(_ r: Recorder) {
    let x: Double = 0.1
    let labelled: NSNumber = NSNumber(double: x)
    let plain = NSNumber(value: x)
    r.record("labelledObjCType", String(cString: labelled.objCType))
    r.record("plainObjCType", String(cString: plain.objCType))
    r.record("labelledString", labelled.stringValue)
    r.record("plainString", plain.stringValue)
    r.record("isEqual", labelled.isEqual(to: plain))
}
