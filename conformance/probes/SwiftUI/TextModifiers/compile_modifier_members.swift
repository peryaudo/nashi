// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_TextModifiers_compile_modifier_members(_ r: Recorder) {
let reference = {
    let base = Color.clear
    let _: any View = base.lineLimit(1).lineLimit(nil).lineLimit(1...).lineLimit(...2).lineLimit(1...2)
    let _: any View = base.lineLimit(2, reservesSpace: true).lineSpacing(1).minimumScaleFactor(0.5)
    let _: any View = base.truncationMode(.head).truncationMode(.middle).truncationMode(.tail)
    let _: any View = base.fixedSize().fixedSize(horizontal: true, vertical: false)
    let _: any View = base.textCase(.uppercase).textCase(.lowercase).textCase(nil).kerning(1)
    let _: any View = base.underline().underline(true, pattern: .dot, color: .red)
    let _: any View = base.strikethrough().strikethrough(false, pattern: .dash, color: nil)
    let _: any View = base.textSelection(.enabled).textSelection(.disabled)
    let _: Text = Text(verbatim: "a").kerning(1).underline().underline(true, color: .red)
    let _: Text = Text(verbatim: "a").underline(true, pattern: .dashDot).strikethrough()
    let _: Text = Text(verbatim: "a").strikethrough(true, color: .red).strikethrough(true, pattern: .dashDotDot, color: nil)
    let _: [Text.LineStyle.Pattern] = [.solid, .dot, .dash, .dashDot, .dashDotDot]
    let _: [Text.Case] = [.uppercase, .lowercase]
    let _: [Text.TruncationMode] = [.head, .middle, .tail]
    let enabled: EnabledTextSelectability = .enabled
    let disabled: DisabledTextSelectability = .disabled
    let selectabilities: [any TextSelectability.Type] = [type(of: enabled), type(of: disabled)]
    let _: [Bool] = selectabilities.map { $0.allowsSelection }
}
_ = reference
r.record("compiles", true)
}
