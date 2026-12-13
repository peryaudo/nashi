// SPDX-License-Identifier: Apache-2.0
// G11: Swift-only stored properties read by key with direct ivar access.
import Foundation
import ProbeKit

private final class Hidden: NSObject {
    var hidden: Int = 3
    var _under: Int = 4
    var plain: Int = 5
    override func value(forUndefinedKey key: String) -> Any? { "undefined" }
}

private final class HiddenOff: NSObject {
    var hidden: Int = 3
    var _under: Int = 4
    override class var accessInstanceVariablesDirectly: Bool { false }
    override func value(forUndefinedKey key: String) -> Any? { "undefined" }
}

func probe_Foundation_KVC_g11_swift_stored_ivars(_ r: Recorder) {
    let o = Hidden()
    r.record("hidden", String(describing: o.value(forKey: "hidden") ?? "nil"))
    r.record("under", String(describing: o.value(forKey: "_under") ?? "nil"))
    r.record("under_no_prefix", String(describing: o.value(forKey: "under") ?? "nil"))
    r.record("plain", String(describing: o.value(forKey: "plain") ?? "nil"))
    let f = HiddenOff()
    r.record("off_hidden", String(describing: f.value(forKey: "hidden") ?? "nil"))
    r.record("off_under", String(describing: f.value(forKey: "_under") ?? "nil"))
}
