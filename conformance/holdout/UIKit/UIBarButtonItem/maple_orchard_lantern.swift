// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Listener: NSObject {
    @objc func hear() {}
}

@MainActor
func probe_UIKit_UIBarButtonItem_maple_orchard_lantern(_ r: Recorder) {
    let listener = Listener()
    let item = UIBarButtonItem(title: "Archive all", style: .prominent, target: listener, action: #selector(Listener.hear))
    r.record("title", item.title)
    r.record("style", item.style.rawValue)
    r.record("state", [item.isEnabled, item.isSelected, item.isHidden, item.image != nil, item.customView != nil])
    r.record("width", item.width)
    r.record("tag", item.tag)
    r.record("wired", [item.target === listener, item.action == #selector(Listener.hear)])
}
