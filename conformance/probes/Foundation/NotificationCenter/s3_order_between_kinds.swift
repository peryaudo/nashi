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

func probe_Foundation_NotificationCenter_s3_order_between_kinds(_ r: Recorder) {
    let ctx = PCtx()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.s3_order_between_kinds.A")
    let o1 = PObs(ctx, "obs1")
    let o2 = PObs(ctx, "obs2")
    let t1 = center.addObserver(forName: a, object: nil, queue: nil) { _ in ctx.items.append("block1") }
    center.addObserver(o1, selector: #selector(PObs.received(_:)), name: a, object: nil)
    let t2 = center.addObserver(forName: a, object: nil, queue: nil) { _ in ctx.items.append("block2") }
    center.addObserver(o2, selector: #selector(PObs.received(_:)), name: a, object: nil)
    center.post(name: a, object: nil)
    r.record("log", ctx.items)
    center.removeObserver(t1)
    center.removeObserver(t2)
    center.removeObserver(o1)
    center.removeObserver(o2)
}
