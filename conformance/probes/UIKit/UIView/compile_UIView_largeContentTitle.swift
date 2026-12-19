// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_largeContentTitle(_ r: Recorder) {
    let _: (UIView) -> String? = { $0.largeContentTitle }
    let _: (UIView, String?) -> Void = { $0.largeContentTitle = $1 }
    r.record("compiled", true)
}
