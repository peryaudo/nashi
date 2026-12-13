// SPDX-License-Identifier: Apache-2.0
// V3: a two-step validation path reaches the last object.
import Foundation
import ProbeKit

private final class Leaf: NSObject {
    @objc var count: NSNumber = 1
    var log: [String] = []
    @objc func validateCount(_ p: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        log.append("validateCount")
        p.pointee = NSNumber(value: 8)
    }
}
private final class Branch: NSObject {
    @objc var leaf = Leaf()
}
private final class Tree: NSObject {
    @objc var branch = Branch()
}

func probe_Foundation_KVC_v3_key_path_other(_ r: Recorder) {
    let t = Tree()
    var v: AnyObject? = NSNumber(value: 3)
    do { try t.validateValue(&v, forKeyPath: "branch.leaf.count") } catch {}
    r.record("value", (v as? NSNumber)?.intValue)
    r.record("log", t.branch.leaf.log)
}
