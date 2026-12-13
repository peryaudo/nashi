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

func probe_Foundation_NotificationCenter_s8_remove_whole_observer(_ r: Recorder) {
    let ctx = PCtx()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.s8_remove_whole_observer.A")
    let b = Notification.Name("probe.NotificationCenter.s8_remove_whole_observer.B")
    let c = Notification.Name("probe.NotificationCenter.s8_remove_whole_observer.C")
    let sender = NSObject()
    let obs = PObs(ctx, "obs")
    var blockCalls = 0
    final class Box: @unchecked Sendable { var calls = 0 }
    let box = Box()
    for name in [a, b, c] {
        center.addObserver(obs, selector: #selector(PObs.received(_:)), name: name, object: sender)
    }
    let token = center.addObserver(forName: a, object: nil, queue: nil) { _ in box.calls += 1 }
    center.removeObserver(obs)
    var counts: [Int] = []
    for name in [a, b, c] {
        let before = obs.calls
        center.post(name: name, object: sender)
        counts.append(obs.calls - before)
    }
    blockCalls = box.calls
    r.record("calls_per_name", counts)
    r.record("block_calls", blockCalls)
    center.removeObserver(token)
}
