// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_performsActionsWhilePresentingModally(_ r: Recorder) {
    let _: (UIViewController) -> Bool = { $0.performsActionsWhilePresentingModally }
    r.record("compiled", true)
}
