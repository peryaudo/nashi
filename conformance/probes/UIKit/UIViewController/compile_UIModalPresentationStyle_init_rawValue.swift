// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIModalPresentationStyle_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIModalPresentationStyle? = { UIModalPresentationStyle(rawValue: $0) }
    r.record("compiled", true)
}
