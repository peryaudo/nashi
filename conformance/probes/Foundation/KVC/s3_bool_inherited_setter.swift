// SPDX-License-Identifier: Apache-2.0
// S3: NSNumber assigned to a Bool setter inherited from a superclass.
import Foundation
import ProbeKit

private class Base: NSObject {
    var stored = false
    @objc var flag: Bool {
        get { stored }
        set { stored = newValue }
    }
}
private final class Derived: Base {}

func probe_Foundation_KVC_s3_bool_inherited_setter(_ r: Recorder) {
    let o = Derived()
    o.setValue(NSNumber(value: 2), forKey: "flag")
    r.record("from_2", o.stored)
    o.setValue(NSNumber(value: 0), forKey: "flag")
    r.record("from_0", o.stored)
    o.setValue(NSNumber(value: 0.5), forKey: "flag")
    r.record("from_half", o.stored)
}
