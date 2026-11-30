// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t3_labelled_int_matches_init_value(_ r: Recorder) {
    let x: Int32 = -70000
    let labelled: NSNumber = NSNumber(int: x)
    let plain = NSNumber(value: x)
    r.record("labelledObjCType", String(cString: labelled.objCType))
    r.record("plainObjCType", String(cString: plain.objCType))
    r.record("labelledString", labelled.stringValue)
    r.record("plainString", plain.stringValue)
    r.record("isEqual", labelled.isEqual(to: plain))
}
