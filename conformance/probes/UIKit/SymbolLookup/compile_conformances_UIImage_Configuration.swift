// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_conformances_UIImage_Configuration(_ r: Recorder) {
    func need<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSCoding & NSCopying & NSObjectProtocol & NSSecureCoding & Sendable & SendableMetatype>(_: T.Type) {}
    need(UIImage.Configuration.self)
    r.record("compiles", true)
}
