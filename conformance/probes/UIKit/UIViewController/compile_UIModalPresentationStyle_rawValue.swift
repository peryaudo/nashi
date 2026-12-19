// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIModalPresentationStyle_rawValue(_ r: Recorder) {
    let _: (UIModalPresentationStyle) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
