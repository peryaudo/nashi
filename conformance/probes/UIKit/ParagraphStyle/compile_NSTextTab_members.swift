// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSTextTab_members(_ r: Recorder) {
    let _: (NSTextAlignment, CGFloat, [NSTextTab.OptionKey: Any]) -> NSTextTab = {
        NSTextTab(textAlignment: $0, location: $1, options: $2)
    }
    let _: (NSTextAlignment, CGFloat) -> NSTextTab = { NSTextTab(textAlignment: $0, location: $1) }
    let _: (NSCoder) -> NSTextTab? = { NSTextTab(coder: $0) }
    let _: (NSTextTab) -> CGFloat = { $0.location }
    let _: (NSTextTab) -> NSTextAlignment = { $0.alignment }
    let _: (NSTextTab) -> [NSTextTab.OptionKey: Any] = { $0.options }
    let _: (Locale?) -> CharacterSet = { NSTextTab.columnTerminators(for: $0) }
    let _: (NSTextTab, NSZone?) -> Any = { $0.copy(with: $1) }
    let _: (NSTextTab, NSCoder) -> Void = { $0.encode(with: $1) }
    let _: () -> Bool = { NSTextTab.supportsSecureCoding }
    r.record("compiled", true)
}
