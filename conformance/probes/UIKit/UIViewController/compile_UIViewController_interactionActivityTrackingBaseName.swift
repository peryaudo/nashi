// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_interactionActivityTrackingBaseName(_ r: Recorder) {
    let _: (UIViewController) -> String? = { $0.interactionActivityTrackingBaseName }
    let _: (UIViewController, String?) -> Void = { $0.interactionActivityTrackingBaseName = $1 }
    r.record("compiled", true)
}
