// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_writing_direction_nil(_ r: Recorder) {
    let value = NSParagraphStyle.defaultWritingDirection(forLanguage: nil)
    r.record("nil", value.rawValue)
}
