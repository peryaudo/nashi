// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRenderer_allowsImageOutput(_ r: Recorder) {
    let call: (UIGraphicsRenderer) -> Bool = { $0.allowsImageOutput }
    _ = call
    r.record("compiles", true)
}
