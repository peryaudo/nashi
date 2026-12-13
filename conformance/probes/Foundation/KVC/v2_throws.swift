// SPDX-License-Identifier: Apache-2.0
// V2: a validator may throw.
import Foundation
import ProbeKit

private final class Bad: NSObject {
    @objc var s: String = "x"
    @objc func validateS(_ p: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        throw NSError(domain: "d", code: 7)
    }
}

func probe_Foundation_KVC_v2_throws(_ r: Recorder) {
    let o = Bad()
    var v: AnyObject? = "orig" as NSString
    do {
        try o.validateValue(&v, forKey: "s")
        r.record("threw", false)
    } catch let e as NSError {
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
    } catch {
        r.record("threw", true)
    }
}
