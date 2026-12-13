// SPDX-License-Identifier: Apache-2.0
// T4: a Bool property takes strings and numbers.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_s3_bool(_ r: Recorder) {
    let o = Sc()
    o.b = false
    o.setValue("YES" as NSString, forKey: "b")
    r.record("from_YES", o.b)
    o.setValue("no" as NSString, forKey: "b")
    r.record("from_no", o.b)
    o.setValue(NSNumber(value: 2), forKey: "b")
    r.record("from_2", o.b)
}
