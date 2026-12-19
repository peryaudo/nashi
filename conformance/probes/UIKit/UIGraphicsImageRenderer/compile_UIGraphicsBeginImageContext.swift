// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsBeginImageContext(_ r: Recorder) {
    let call: (CGSize) -> Void = UIGraphicsBeginImageContext
    _ = call
    r.record("compiles", true)
}
