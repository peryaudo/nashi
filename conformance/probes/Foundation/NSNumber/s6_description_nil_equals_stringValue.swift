// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s6_description_nil_equals_stringValue(_ r: Recorder) {
    let bool = NSNumber(value: true)
    r.record("boolDescription", bool.description(withLocale: nil))
    r.record("boolStringValue", bool.stringValue)
    let int = NSNumber(value: Int(42))
    r.record("intDescription", int.description(withLocale: nil))
    r.record("intStringValue", int.stringValue)
    let uint64 = NSNumber(value: UInt64.max)
    r.record("uint64Description", uint64.description(withLocale: nil))
    r.record("uint64StringValue", uint64.stringValue)
    let float = NSNumber(value: Float(0.1))
    r.record("floatDescription", float.description(withLocale: nil))
    r.record("floatStringValue", float.stringValue)
    let double = NSNumber(value: Double(1234.5))
    r.record("doubleDescription", double.description(withLocale: nil))
    r.record("doubleStringValue", double.stringValue)
}
