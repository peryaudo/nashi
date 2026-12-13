// SPDX-License-Identifier: Apache-2.0
// V2: a validator may replace the value.
import Foundation
import ProbeKit

private final class Fix: NSObject {
    @objc var s: String = "x"
    @objc func validateS(_ p: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        p.pointee = "fixed" as NSString
    }
}

func probe_Foundation_KVC_v2_replace(_ r: Recorder) {
    let o = Fix()
    var v: AnyObject? = "orig" as NSString
    var threw = false
    do { try o.validateValue(&v, forKey: "s") } catch { threw = true }
    r.record("threw", threw)
    r.record("value", v as? String)
}
