// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_option_key_values(_ r: Recorder) {
    let key = NSTextTab.OptionKey.columnTerminators
    r.record("raw", key.rawValue)
    r.record("equalsRebuilt", key == NSTextTab.OptionKey(rawValue: key.rawValue))
    r.record("differsFromOther", key == NSTextTab.OptionKey(rawValue: "other"))
    r.record("customRaw", NSTextTab.OptionKey(rawValue: "custom").rawValue)
}
