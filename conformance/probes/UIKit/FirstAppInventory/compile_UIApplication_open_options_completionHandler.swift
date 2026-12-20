// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_open_options_completionHandler(_ r: Recorder) {
    let reference = { (app: UIApplication, url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any], completion: @MainActor @Sendable (Bool) -> Void) in
        app.open(url, options: options, completionHandler: completion)
        app.open(url)
    }
    _ = reference
    r.record("compiles", true)
}
