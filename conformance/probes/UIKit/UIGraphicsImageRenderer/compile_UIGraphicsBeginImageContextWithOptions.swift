// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsBeginImageContextWithOptions(_ r: Recorder) {
    let call: (CGSize, Bool, CGFloat) -> Void = UIGraphicsBeginImageContextWithOptions
    _ = call
    r.record("compiles", true)
}
