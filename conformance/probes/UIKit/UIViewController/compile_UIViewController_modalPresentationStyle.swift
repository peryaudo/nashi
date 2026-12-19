// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_modalPresentationStyle(_ r: Recorder) {
    let _: (UIViewController) -> UIModalPresentationStyle = { $0.modalPresentationStyle }
    let _: (UIViewController, UIModalPresentationStyle) -> Void = { $0.modalPresentationStyle = $1 }
    r.record("compiled", true)
}
