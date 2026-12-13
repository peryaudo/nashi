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

func probe_Foundation_NotificationCenter_s2_selector_filters(_ r: Recorder) {
    let ctx = PCtx()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.s2_selector_filters.A")
    let b = Notification.Name("probe.NotificationCenter.s2_selector_filters.B")
    let o1 = NSObject()
    let o2 = NSObject()
    let nameOnly = PObs(ctx, "nameOnly")
    let objectOnly = PObs(ctx, "objectOnly")
    let both = PObs(ctx, "both")
    let neither = PObs(ctx, "neither")
    center.addObserver(nameOnly, selector: #selector(PObs.received(_:)), name: a, object: nil)
    center.addObserver(objectOnly, selector: #selector(PObs.received(_:)), name: nil, object: o1)
    center.addObserver(both, selector: #selector(PObs.received(_:)), name: a, object: o1)
    center.addObserver(neither, selector: #selector(PObs.received(_:)), name: nil, object: nil)
    let posts: [(String, Notification.Name, NSObject?)] = [
        ("A-nil", a, nil), ("A-o1", a, o1), ("A-o2", a, o2),
        ("B-nil", b, nil), ("B-o1", b, o1), ("B-o2", b, o2),
    ]
    for (tag, name, object) in posts {
        ctx.current = tag
        center.post(name: name, object: object)
    }
    r.record("name_A_object_nil", nameOnly.seen)
    r.record("name_nil_object_o1", objectOnly.seen)
    r.record("name_A_object_o1", both.seen)
    r.record("name_nil_object_nil", neither.seen)
    for o in [nameOnly, objectOnly, both, neither] { center.removeObserver(o) }
}
