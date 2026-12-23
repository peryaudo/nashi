// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Receiver: NSObject {
    @objc func fire() {}
}

@MainActor
func probe_UIKit_UIBarButtonItem_target_weak_reference(_ r: Recorder) {
    weak var watched: Receiver?
    var item: UIBarButtonItem?
    autoreleasepool {
        let receiver = Receiver()
        watched = receiver
        item = UIBarButtonItem(title: "T", style: .plain, target: receiver, action: #selector(Receiver.fire))
    }
    r.record("released", watched == nil)
    r.record("hasTarget", item?.target != nil)
    r.record("keepsAction", item?.action != nil)
}
