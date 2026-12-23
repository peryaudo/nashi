// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Receiver: NSObject {
    @objc func fire() {}
}

@MainActor
func probe_UIKit_UIBarButtonItem_assignment_to_system_item(_ r: Recorder) {
    let item = UIBarButtonItem(barButtonSystemItem: .done, target: nil, action: nil)
    item.title = "Named"
    r.record("title", item.title)
    r.record("imageAfterTitle", item.image != nil)
    let picture = UIImage()
    item.image = picture
    r.record("sameImage", item.image === picture)
    r.record("titleAfterImage", item.title)
    item.style = .plain
    r.record("style", item.style.rawValue)
    item.action = #selector(Receiver.fire)
    r.record("action", item.action != nil)
}
