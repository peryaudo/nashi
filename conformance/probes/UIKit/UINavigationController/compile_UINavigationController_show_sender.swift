// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_show_sender(_ r: Recorder) {
    let _: (UINavigationController, UIViewController, Any?) -> Void = { $0.show($1, sender: $2) }
    r.record("compiled", true)
}
