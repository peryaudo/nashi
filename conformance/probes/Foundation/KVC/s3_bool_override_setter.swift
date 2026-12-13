// SPDX-License-Identifier: Apache-2.0
// S3: NSNumber assigned to a Bool setter overridden in a subclass.
import Foundation
import ProbeKit

private class Base: NSObject {
    var stored = false
    @objc var flag: Bool {
        get { stored }
        set { stored = newValue }
    }
}
private final class Derived: Base {
    var overrideCalls = 0
    @objc override var flag: Bool {
        get { stored }
        set { overrideCalls += 1; stored = !newValue }
    }
}

func probe_Foundation_KVC_s3_bool_override_setter(_ r: Recorder) {
    let o = Derived()
    o.setValue(NSNumber(value: 2), forKey: "flag")
    r.record("calls", o.overrideCalls)
    r.record("from_2", o.stored)
    o.setValue(NSNumber(value: 0), forKey: "flag")
    r.record("from_0", o.stored)
}
