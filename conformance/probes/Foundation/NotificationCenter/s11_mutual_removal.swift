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

func probe_Foundation_NotificationCenter_s11_mutual_removal(_ r: Recorder) {
    let ctx = PCtx()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.s11_mutual_removal.A")
    let x = PObs(ctx, "x")
    let y = PObs(ctx, "y")
    x.onReceive = { center.removeObserver(y) }
    y.onReceive = { center.removeObserver(x) }
    center.addObserver(x, selector: #selector(PObs.received(_:)), name: a, object: nil)
    center.addObserver(y, selector: #selector(PObs.received(_:)), name: a, object: nil)
    center.post(name: a, object: nil)
    let first = x.calls + y.calls
    center.post(name: a, object: nil)
    r.record("methods_called_first_post", first)
    r.record("methods_called_second_post", x.calls + y.calls - first)
    center.removeObserver(x)
    center.removeObserver(y)
}
