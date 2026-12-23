// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_text_lists_empty(_ r: Recorder) {
    r.record("default", NSParagraphStyle.default.textLists.count)
    r.record("immutable", NSParagraphStyle().textLists.count)
    let s = NSMutableParagraphStyle()
    r.record("mutable", s.textLists.count)
    s.textLists = []
    r.record("assignedEmpty", s.textLists.count)
}
