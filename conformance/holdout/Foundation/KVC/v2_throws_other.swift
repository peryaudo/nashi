// SPDX-License-Identifier: Apache-2.0
// V2: a validator may throw its own error.
import Foundation
import ProbeKit

private final class Refuse: NSObject {
    @objc var title: String = ""
    @objc func validateTitle(_ p: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        throw NSError(domain: "title.check", code: 42)
    }
}

func probe_Foundation_KVC_v2_throws_other(_ r: Recorder) {
    let o = Refuse()
    var v: AnyObject? = "draft" as NSString
    do {
        try o.validateValue(&v, forKey: "title")
        r.record("threw", false)
    } catch let e as NSError {
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
    } catch {
        r.record("threw", true)
    }
}
