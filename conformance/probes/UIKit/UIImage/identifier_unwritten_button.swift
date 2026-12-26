// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_identifier_unwritten_button(_ r: Recorder) {
    r.record("custom", UIButton(frame: .zero).accessibilityIdentifier as Any?)
    r.record("system", UIButton(type: .system).accessibilityIdentifier as Any?)
}
