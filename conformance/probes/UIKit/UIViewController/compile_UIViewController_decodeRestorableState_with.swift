// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_decodeRestorableState_with(_ r: Recorder) {
    let _: (UIViewController, NSCoder) -> Void = { $0.decodeRestorableState(with: $1) }
    r.record("compiled", true)
}
