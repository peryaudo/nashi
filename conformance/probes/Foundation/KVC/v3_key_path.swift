// SPDX-License-Identifier: Apache-2.0
// V3: validateValue(_:forKeyPath:) reaches the validator of the last object.
import Foundation
import ProbeKit

private final class Inner: NSObject {
    @objc var s: String = "x"
    var log: [String] = []
    @objc func validateS(_ p: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        log.append("validateS")
        p.pointee = "inner" as NSString
    }
}
private final class Root: NSObject {
    @objc var a = Inner()
}

func probe_Foundation_KVC_v3_key_path(_ r: Recorder) {
    let root = Root()
    var v: AnyObject? = "orig" as NSString
    do { try root.validateValue(&v, forKeyPath: "a.s") } catch {}
    r.record("value", v as? String)
    r.record("log", root.a.log)
}
