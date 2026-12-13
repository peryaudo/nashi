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

func probe_Foundation_NotificationCenter_s12_method_posts(_ r: Recorder) {
    let ctx = PCtx()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.s12_method_posts.A")
    let b = Notification.Name("probe.NotificationCenter.s12_method_posts.B")
    let obs = PObs(ctx, "obs")
    let token = center.addObserver(forName: b, object: nil, queue: nil) { _ in ctx.items.append("B") }
    obs.onReceive = { center.post(name: b, object: nil) }
    center.addObserver(obs, selector: #selector(PObs.received(_:)), name: a, object: nil)
    obs.onReceive = {
        ctx.items.append("A-begin")
        center.post(name: b, object: nil)
        ctx.items.append("A-end")
    }
    center.post(name: a, object: nil)
    r.record("log", ctx.items)
    center.removeObserver(obs)
    center.removeObserver(token)
}
