// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Log: @unchecked Sendable {
    var entries: [String] = []
}

private final class Screen: UIViewController {
    let log: Log
    init(_ log: Log) {
        self.log = log
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { nil }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        log.entries.append("viewWillAppear")
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        log.entries.append("viewDidAppear")
    }
}

/// Where viewDidAppear of a window's first root falls against blocks on the main queue.
@MainActor
func probe_UIKit_UIViewController_appearance_against_main_queue(_ r: Recorder) {
    let log = Log()
    let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    DispatchQueue.main.async { log.entries.append("queued before the root") }
    window.rootViewController = Screen(log)
    window.makeKeyAndVisible()
    log.entries.append("visible returned")
    window.layoutIfNeeded()
    log.entries.append("layout returned")
    DispatchQueue.main.async {
        log.entries.append("queued after layout")
        DispatchQueue.main.async {
            log.entries.append("queued by that block")
            DispatchQueue.main.async { log.entries.append("queued third in the chain") }
        }
    }
    ProbeRunLoop.run(for: 0.2)
    r.record("order", log.entries)
}
