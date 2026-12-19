// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRenderer_runDrawingActions(_ r: Recorder) {
    let call: (UIGraphicsRenderer) throws -> Void = { try $0.runDrawingActions({ _ in }, completionActions: { _ in }) }
    _ = call
    r.record("compiles", true)
}
