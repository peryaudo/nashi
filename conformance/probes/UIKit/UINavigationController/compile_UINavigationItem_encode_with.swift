// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_encode_with(_ r: Recorder) {
    let _: (UINavigationItem, NSCoder) -> Void = { $0.encode(with: $1) }
    r.record("compiled", true)
}
