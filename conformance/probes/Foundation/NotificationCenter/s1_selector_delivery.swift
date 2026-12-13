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

func probe_Foundation_NotificationCenter_s1_selector_delivery(_ r: Recorder) {
    let ctx = PCtx()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.s1_selector_delivery.A")
    let sender = NSObject()
    let obs = PObs(ctx, "obs")

    obs.onReceive = { ctx.items.append("method") }
    center.addObserver(obs, selector: #selector(PObs.received(_:)), name: a, object: nil)
    ctx.items.append("before")
    center.post(name: a, object: sender, userInfo: ["k": 1])
    ctx.items.append("after")

    r.record("calls", obs.calls)
    r.record("name", obs.names.first ?? "")
    r.record("object_identical", obs.lastObject === sender)
    r.record("value", obs.lastValue)
    r.record("log", ctx.items)
    center.removeObserver(obs)
}
