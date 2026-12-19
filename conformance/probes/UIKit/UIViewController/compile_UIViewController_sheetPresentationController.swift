// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_sheetPresentationController(_ r: Recorder) {
    let _: (UIViewController) -> UISheetPresentationController? = { $0.sheetPresentationController }
    r.record("compiled", true)
}
