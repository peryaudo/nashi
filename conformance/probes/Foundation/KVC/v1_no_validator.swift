// SPDX-License-Identifier: Apache-2.0
// V1: with no validate<Key>, validation succeeds and keeps the value.
import Foundation
import ProbeKit

private final class Val: NSObject {
    @objc var s: String = "x"
}

func probe_Foundation_KVC_v1_no_validator(_ r: Recorder) {
    let o = Val()
    let orig = "orig" as NSString
    var v: AnyObject? = orig
    var threw = false
    do { try o.validateValue(&v, forKey: "s") } catch { threw = true }
    r.record("threw", threw)
    r.record("same", v === orig)
}
