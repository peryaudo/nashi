// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSTextTab_OptionKey(_ r: Recorder) {
    func requireEquatable<T: Equatable>(_ type: T.Type) {}
    requireEquatable(NSTextTab.OptionKey.self)
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(NSTextTab.OptionKey.self)
    func requireRawRepresentable<T: RawRepresentable>(_ type: T.Type) {}
    requireRawRepresentable(NSTextTab.OptionKey.self)
    func requireSendable<T: Sendable>(_ type: T.Type) {}
    requireSendable(NSTextTab.OptionKey.self)
    func requireSendableMetatype<T: SendableMetatype>(_ type: T.Type) {}
    requireSendableMetatype(NSTextTab.OptionKey.self)
    let _: NSTextTab.OptionKey = NSTextTab.OptionKey.columnTerminators
    let _: (String) -> NSTextTab.OptionKey = { NSTextTab.OptionKey(rawValue: $0) }
    let _: (NSTextTab.OptionKey) -> String = { $0.rawValue }
    r.record("compiled", true)
}
