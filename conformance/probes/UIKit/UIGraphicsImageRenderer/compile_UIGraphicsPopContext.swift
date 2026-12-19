// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsPopContext(_ r: Recorder) {
    let call: () -> Void = UIGraphicsPopContext
    _ = call
    r.record("compiles", true)
}
