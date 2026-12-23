// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_secure_coding_support(_ r: Recorder) {
    r.record("shadow", NSShadow.supportsSecureCoding)
    r.record("attachment", NSTextAttachment.supportsSecureCoding)
}
