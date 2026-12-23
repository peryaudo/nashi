// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_secure_coding_support(_ r: Recorder) {
    r.record("style", NSParagraphStyle.supportsSecureCoding)
    r.record("mutable", NSMutableParagraphStyle.supportsSecureCoding)
    r.record("tab", NSTextTab.supportsSecureCoding)
}
