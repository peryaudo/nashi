// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_large_unknown_before_negative(_ r: Recorder) {
    let root = UIViewController()
    root.title = "Library"
    let nav = UINavigationController(rootViewController: root)
    let candidate = UINavigationItem.LargeTitleDisplayMode(rawValue: -1)
    r.record("constructed", candidate?.rawValue)
    if let candidate {
        root.navigationItem.largeTitleDisplayMode = candidate
        r.record("stored", root.navigationItem.largeTitleDisplayMode.rawValue)
    }
    r.record("rootIsTop", nav.topViewController === root)
    r.record("navigationViewLoaded", nav.isViewLoaded)
    r.record("rootViewLoaded", root.isViewLoaded)
}
