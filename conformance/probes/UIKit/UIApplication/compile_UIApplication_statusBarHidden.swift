// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_UIApplication_statusBarHidden(_ r: Recorder) {
    let _: (UIApplication, Bool) -> Bool = { app, x0 in app.isStatusBarHidden = x0; return app.isStatusBarHidden }
    r.record("compiled", true)
}
