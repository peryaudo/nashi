// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_repeated_finish_of_placeholder_identifier(_ r: Recorder) {
    let app = UIApplication.shared
    for _ in 0..<3 { app.endBackgroundTask(.invalid) }
    let identifier = app.beginBackgroundTask(expirationHandler: nil)
    r.record("stillInvalid", identifier == .invalid)
    app.endBackgroundTask(identifier)
}
