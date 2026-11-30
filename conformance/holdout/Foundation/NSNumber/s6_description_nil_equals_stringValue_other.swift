// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s6_description_nil_equals_stringValue_other(_ r: Recorder) {
    let int8 = NSNumber(value: Int8(-3))
    r.record("int8Description", int8.description(withLocale: nil))
    r.record("int8StringValue", int8.stringValue)
    let double = NSNumber(value: Double(2.5))
    r.record("doubleDescription", double.description(withLocale: nil))
    r.record("doubleStringValue", double.stringValue)
    let boolFalse = NSNumber(value: false)
    r.record("boolFalseDescription", boolFalse.description(withLocale: nil))
    r.record("boolFalseStringValue", boolFalse.stringValue)
}
