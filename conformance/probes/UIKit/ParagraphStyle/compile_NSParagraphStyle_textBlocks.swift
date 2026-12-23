// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSParagraphStyle_textBlocks(_ r: Recorder) {
    let _: (NSParagraphStyle) -> [NSTextBlock] = { $0.textBlocks }
    let _: (NSMutableParagraphStyle, [NSTextBlock]) -> Void = { $0.textBlocks = $1 }
    r.record("compiled", true)
}
