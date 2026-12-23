// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSParagraphStyle_textLists(_ r: Recorder) {
    let _: (NSParagraphStyle) -> [NSTextList] = { $0.textLists }
    let _: (NSMutableParagraphStyle, [NSTextList]) -> Void = { $0.textLists = $1 }
    r.record("compiled", true)
}
