// SPDX-License-Identifier: Apache-2.0
// P5: setValue(_:forKeyPath:) through an array sets each element.
import Foundation
import ProbeKit

private final class Node: NSObject {
    @objc var name: String?
    init(_ name: String?) { self.name = name }
}
private final class Many: NSObject {
    @objc var items: NSArray = [Node("a"), Node("b")]
}

func probe_Foundation_KVC_p5_set_collection(_ r: Recorder) {
    let h = Many()
    h.setValue("same", forKeyPath: "items.name")
    r.record("names", h.items.compactMap { ($0 as? Node)?.name })
}
