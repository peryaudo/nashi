// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t3_labelled_unsignedLongLong_matches_init_value_other(_ r: Recorder) {
    let x: UInt64 = UInt64(12)
    let labelled: NSNumber = NSNumber(unsignedLongLong: x)
    let plain = NSNumber(value: x)
    r.record("labelledObjCType", String(cString: labelled.objCType))
    r.record("plainObjCType", String(cString: plain.objCType))
    r.record("labelledString", labelled.stringValue)
    r.record("plainString", plain.stringValue)
    r.record("isEqual", labelled.isEqual(to: plain))
}
