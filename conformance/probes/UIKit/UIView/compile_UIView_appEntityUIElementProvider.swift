// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import AppIntents
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_appEntityUIElementProvider(_ r: Recorder) {
    let _: (UIView) -> ((UIView, AppEntityUIElementsContext) -> [AppEntityUIElement])? = { $0.appEntityUIElementProvider }
    let _: (UIView, ((UIView, AppEntityUIElementsContext) -> [AppEntityUIElement])?) -> Void = { $0.appEntityUIElementProvider = $1 }
    r.record("compiled", true)
}
