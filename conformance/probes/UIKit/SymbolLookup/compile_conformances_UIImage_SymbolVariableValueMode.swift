// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_conformances_UIImage_SymbolVariableValueMode(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    need(UIImage.SymbolVariableValueMode.self)
    r.record("compiles", true)
}
