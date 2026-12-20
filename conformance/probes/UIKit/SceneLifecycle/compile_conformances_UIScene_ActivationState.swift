// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_conformances_UIScene_ActivationState(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype & BitwiseCopyable>(_: T.Type) {}
    require(UIScene.ActivationState.self)
    r.record("compiled", true)
}
