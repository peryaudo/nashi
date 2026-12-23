// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSParagraphStyle_members(_ r: Recorder) {
    let _: () -> NSParagraphStyle = { NSParagraphStyle() }
    let _: (NSCoder) -> NSParagraphStyle? = { NSParagraphStyle(coder: $0) }
    let _: () -> NSParagraphStyle = { NSParagraphStyle.default }
    let _: (String?) -> NSWritingDirection = { NSParagraphStyle.defaultWritingDirection(forLanguage: $0) }
    let _: (NSParagraphStyle, NSZone?) -> Any = { $0.copy(with: $1) }
    let _: (NSParagraphStyle, NSZone?) -> Any = { $0.mutableCopy(with: $1) }
    let _: (NSParagraphStyle, NSCoder) -> Void = { $0.encode(with: $1) }
    let _: () -> Bool = { NSParagraphStyle.supportsSecureCoding }
    r.record("compiled", true)
}
