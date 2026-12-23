// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_attachment_character_value(_ r: Recorder) {
    let value = NSTextAttachment.character
    r.record("value", value)
    r.record("isObjectReplacement", value == 0xFFFC)
}
