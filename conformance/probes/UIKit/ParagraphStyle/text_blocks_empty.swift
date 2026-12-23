// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_text_blocks_empty(_ r: Recorder) {
    r.record("default", NSParagraphStyle.default.textBlocks.count)
    r.record("immutable", NSParagraphStyle().textBlocks.count)
    let s = NSMutableParagraphStyle()
    r.record("mutable", s.textBlocks.count)
    s.textBlocks = []
    r.record("assignedEmpty", s.textBlocks.count)
}
