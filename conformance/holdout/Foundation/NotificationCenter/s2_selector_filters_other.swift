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

func probe_Foundation_NotificationCenter_s2_selector_filters_other(_ r: Recorder) {
    let ctx = PCtx()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.s2_selector_filters_other.X")
    let b = Notification.Name("probe.NotificationCenter.s2_selector_filters_other.Y")
    let p = NSObject()
    let q = NSObject()
    let objectOnly = PObs(ctx, "objectOnly")
    let both = PObs(ctx, "both")
    let nameOnly = PObs(ctx, "nameOnly")
    let neither = PObs(ctx, "neither")
    center.addObserver(objectOnly, selector: #selector(PObs.received(_:)), name: nil, object: q)
    center.addObserver(both, selector: #selector(PObs.received(_:)), name: b, object: q)
    center.addObserver(nameOnly, selector: #selector(PObs.received(_:)), name: b, object: nil)
    center.addObserver(neither, selector: #selector(PObs.received(_:)), name: nil, object: nil)
    let posts: [(String, Notification.Name, NSObject?)] = [
        ("Y-q", b, q), ("X-q", a, q), ("Y-p", b, p), ("X-nil", a, nil), ("Y-nil", b, nil), ("X-p", a, p),
    ]
    for (tag, name, object) in posts {
        ctx.current = tag
        center.post(name: name, object: object)
    }
    r.record("name_Y_object_nil", nameOnly.seen)
    r.record("name_nil_object_q", objectOnly.seen)
    r.record("name_Y_object_q", both.seen)
    r.record("name_nil_object_nil", neither.seen)
    for o in [nameOnly, objectOnly, both, neither] { center.removeObserver(o) }
}
