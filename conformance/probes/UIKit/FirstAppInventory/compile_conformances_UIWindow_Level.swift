// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_conformances_UIWindow_Level(_ r: Recorder) {
    func require<T: BitwiseCopyable & Comparable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(UIWindow.Level.self)
    r.record("compiles", true)
}
