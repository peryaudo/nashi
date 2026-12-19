// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_type_UIModalPresentationStyle(_ r: Recorder) {
    let _: UIModalPresentationStyle.Type = UIModalPresentationStyle.self
    r.record("compiled", true)
}
