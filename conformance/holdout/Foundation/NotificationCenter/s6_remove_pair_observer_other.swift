// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class PCtx: @unchecked Sendable {
    var current = ""
    var items: [String] = []
}

private final class PObs: NSObject, @unchecked Sendable {
    let ctx: PCtx
    let tag: String
    var calls = 0
    var seen: [String] = []
    var names: [String] = []
    var lastObject: AnyObject?
    var lastValue = -1
    var onReceive: (() -> Void)?
    init(_ ctx: PCtx, _ tag: String) {
        self.ctx = ctx
        self.tag = tag
        super.init()
    }
    @objc func received(_ note: Notification) {
        calls += 1
        seen.append(ctx.current)
        names.append(note.name.rawValue)
        lastObject = note.object as AnyObject?
        lastValue = note.userInfo?["k"] as? Int ?? -1
        ctx.items.append(tag)
        onReceive?()
    }
    @objc func second(_ note: Notification) {
        ctx.items.append(tag + ".second")
    }
}

func probe_Foundation_NotificationCenter_s6_remove_pair_observer_other(_ r: Recorder) {
    let a = Notification.Name("probe.NotificationCenter.s6_remove_pair_observer_other.A")
    let b = Notification.Name("probe.NotificationCenter.s6_remove_pair_observer_other.B")
    let o1 = NSObject()
    let o2 = NSObject()
    let pairs: [(Notification.Name?, NSObject?)] = [(b, o2), (b, nil), (nil, o2), (a, o2), (nil, o1), (a, nil), (a, o1)]
    var counts: [Int] = []
    for (name, object) in pairs {
        let ctx = PCtx()
        let center = NotificationCenter()
        let obs = PObs(ctx, "obs")
        center.addObserver(obs, selector: #selector(PObs.received(_:)), name: a, object: o1)
        center.removeObserver(obs, name: name, object: object)
        center.post(name: a, object: o1)
        counts.append(obs.calls)
        center.removeObserver(obs)
    }
    r.record("calls_per_pair", counts)
}
