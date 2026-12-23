// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class CapturedToken: Sendable {}

@MainActor
func probe_UIKit_UIApplication_background_task_handler_release(_ r: Recorder) {
    let app = UIApplication.shared
    weak var captured: CapturedToken?
    autoreleasepool {
        let token = CapturedToken()
        captured = token
        let identifier = app.beginBackgroundTask(expirationHandler: { _ = token })
        r.record("retainedBeforeEnd", captured != nil)
        app.endBackgroundTask(identifier)
    }
    ProbeRunLoop.run(for: 0.1)
    r.record("retainedAfterEnd", captured != nil)
}
