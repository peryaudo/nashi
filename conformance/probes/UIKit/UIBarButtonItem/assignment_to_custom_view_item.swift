// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Receiver: NSObject {
    @objc func fire() {}
}

@MainActor
func probe_UIKit_UIBarButtonItem_assignment_to_custom_view_item(_ r: Recorder) {
    let view = UIView()
    let item = UIBarButtonItem(customView: view)
    let picture = UIImage()
    item.title = "Over"
    item.image = picture
    item.style = .prominent
    item.action = #selector(Receiver.fire)
    r.record("title", item.title)
    r.record("sameImage", item.image === picture)
    r.record("style", item.style.rawValue)
    r.record("action", item.action != nil)
    r.record("sameView", item.customView === view)
}
