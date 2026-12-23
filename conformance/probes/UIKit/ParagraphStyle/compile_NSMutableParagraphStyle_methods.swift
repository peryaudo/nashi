// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSMutableParagraphStyle_methods(_ r: Recorder) {
    let _: (NSMutableParagraphStyle, NSParagraphStyle) -> Void = { $0.setParagraphStyle($1) }
    let _: (NSMutableParagraphStyle, NSTextTab) -> Void = { $0.addTabStop($1) }
    let _: (NSMutableParagraphStyle, NSTextTab) -> Void = { $0.removeTabStop($1) }
    r.record("compiled", true)
}
