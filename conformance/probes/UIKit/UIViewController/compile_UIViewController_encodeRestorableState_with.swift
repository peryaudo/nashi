// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_encodeRestorableState_with(_ r: Recorder) {
    let _: (UIViewController, NSCoder) -> Void = { $0.encodeRestorableState(with: $1) }
    r.record("compiled", true)
}
