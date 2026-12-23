// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_conformances_UIImage_SymbolConfiguration(_ r: Recorder) {
    func need<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSCoding & NSCopying & NSObjectProtocol & NSSecureCoding & Sendable & SendableMetatype>(_: T.Type) {}
    need(UIImage.SymbolConfiguration.self)
    r.record("compiles", true)
}
