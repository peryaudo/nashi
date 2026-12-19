// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class EmptyTouchDelegate: NSObject, UIGestureRecognizerDelegate {}

@MainActor
func probe_UIKit_TouchEvents_compile_type_UIGestureRecognizerDelegate(_ r: Recorder) {
    let _: any UIGestureRecognizerDelegate = EmptyTouchDelegate()
    r.record("compiled", true)
}
