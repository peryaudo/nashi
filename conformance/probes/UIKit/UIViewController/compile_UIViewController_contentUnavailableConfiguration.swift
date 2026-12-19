// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_contentUnavailableConfiguration(_ r: Recorder) {
    let _: (UIViewController) -> (any UIContentConfiguration)? = { $0.contentUnavailableConfiguration }
    let _: (UIViewController, (any UIContentConfiguration)?) -> Void = { $0.contentUnavailableConfiguration = $1 }
    r.record("compiled", true)
}
