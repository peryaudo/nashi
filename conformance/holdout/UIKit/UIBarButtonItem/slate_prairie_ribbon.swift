// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Watcher: NSObject {
    @objc func notice() {}
}

@MainActor
func probe_UIKit_UIBarButtonItem_slate_prairie_ribbon(_ r: Recorder) {
    weak var watched: Watcher?
    let item = UIBarButtonItem(barButtonSystemItem: .refresh, target: nil, action: #selector(Watcher.notice))
    var strong: Watcher?
    autoreleasepool {
        strong = Watcher()
        watched = strong
        item.target = strong
    }
    r.record("assigned", item.target === watched)
    autoreleasepool { strong = nil }
    r.record("released", watched == nil)
    r.record("empty", item.target == nil)
    r.record("action", item.action != nil)
}
