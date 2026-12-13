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

func probe_Foundation_NotificationCenter_s4_registered_twice(_ r: Recorder) {
    let ctx = PCtx()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.s4_registered_twice.A")
    let obs = PObs(ctx, "obs")
    center.addObserver(obs, selector: #selector(PObs.received(_:)), name: a, object: nil)
    center.addObserver(obs, selector: #selector(PObs.received(_:)), name: a, object: nil)
    center.post(name: a, object: nil)
    r.record("calls_first_post", obs.calls)
    center.removeObserver(obs, name: a, object: nil)
    center.post(name: a, object: nil)
    r.record("calls_after_one_removal", obs.calls)
    center.removeObserver(obs)
}
