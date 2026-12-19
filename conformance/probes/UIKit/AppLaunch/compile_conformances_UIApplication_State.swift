// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_conformances_UIApplication_State(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype & BitwiseCopyable>(_: T.Type) {}
    require(UIApplication.State.self)
    r.record("compiled", true)
}
