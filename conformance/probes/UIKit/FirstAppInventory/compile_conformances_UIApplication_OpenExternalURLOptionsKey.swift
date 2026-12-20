// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_conformances_UIApplication_OpenExternalURLOptionsKey(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(UIApplication.OpenExternalURLOptionsKey.self)
    r.record("compiles", true)
}
