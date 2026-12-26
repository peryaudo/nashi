// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_isVideoAutoplayEnabled(_ r: Recorder) {
    let _: () -> Bool = { UIAccessibility.isVideoAutoplayEnabled }
    r.record("compiled", true)
}
