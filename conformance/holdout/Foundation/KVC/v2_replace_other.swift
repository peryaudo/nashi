// SPDX-License-Identifier: Apache-2.0
// V2: a validator may replace a number.
import Foundation
import ProbeKit

private final class Clamp: NSObject {
    @objc var level: NSNumber = 0
    @objc func validateLevel(_ p: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        p.pointee = NSNumber(value: 10)
    }
}

func probe_Foundation_KVC_v2_replace_other(_ r: Recorder) {
    let o = Clamp()
    var v: AnyObject? = NSNumber(value: 99)
    var threw = false
    do { try o.validateValue(&v, forKey: "level") } catch { threw = true }
    r.record("threw", threw)
    r.record("value", (v as? NSNumber)?.intValue)
}
