// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UITapGestureRecognizer(_ r: Recorder) {
    let _: UIGestureRecognizer.Type = UITapGestureRecognizer.self
    r.record("compiled", true)
}
