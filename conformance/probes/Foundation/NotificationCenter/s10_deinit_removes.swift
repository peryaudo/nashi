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

func probe_Foundation_NotificationCenter_s10_deinit_removes(_ r: Recorder) {
    final class Remover: NSObject, @unchecked Sendable {
        let center: NotificationCenter
        var calls = 0
        init(_ center: NotificationCenter) {
            self.center = center
            super.init()
        }
        @objc func received(_ note: Notification) { calls += 1 }
        deinit { center.removeObserver(self) }
    }
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.s10_deinit_removes.A")
    final class Box: @unchecked Sendable { var calls = 0 }
    let box = Box()
    let token = center.addObserver(forName: a, object: nil, queue: nil) { _ in box.calls += 1 }
    autoreleasepool {
        let remover = Remover(center)
        center.addObserver(remover, selector: #selector(Remover.received(_:)), name: a, object: nil)
    }
    r.record("released", true)
    center.post(name: a, object: nil)
    r.record("post_returned", true)
    r.record("block_calls", box.calls)
    center.removeObserver(token)
}
