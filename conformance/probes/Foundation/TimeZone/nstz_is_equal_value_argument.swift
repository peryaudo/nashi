// SPDX-License-Identifier: Apache-2.0
// U25: a value and other objects as the argument.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_is_equal_value_argument(_ r: Recorder) {
    let a = NSTimeZone(name: "Asia/Tokyo")!
    r.record("value", a.isEqual(to: TimeZone(identifier: "Asia/Tokyo")!))
    r.record("anyValue", a.isEqual(TimeZone(identifier: "Asia/Tokyo")!))
    r.record("other", a.isEqual(to: TimeZone(identifier: "Asia/Seoul")!))
    r.record("nilObject", a.isEqual(nil))
    r.record("string", a.isEqual("Asia/Tokyo"))
}
