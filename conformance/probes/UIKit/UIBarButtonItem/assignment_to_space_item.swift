// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Receiver: NSObject {
    @objc func fire() {}
}

@MainActor
func probe_UIKit_UIBarButtonItem_assignment_to_space_item(_ r: Recorder) {
    let item = UIBarButtonItem.flexibleSpace()
    item.title = "Gap"
    item.style = .prominent
    item.action = #selector(Receiver.fire)
    r.record("title", item.title)
    r.record("style", item.style.rawValue)
    r.record("action", item.action != nil)
    r.record("width", item.width)
    r.record("hasImage", item.image != nil)
}
