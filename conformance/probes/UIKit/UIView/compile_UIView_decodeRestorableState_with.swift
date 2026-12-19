// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_decodeRestorableState_with(_ r: Recorder) {
    let _: (UIView, NSCoder) -> Void = { $0.decodeRestorableState(with: $1) }
    r.record("compiled", true)
}
