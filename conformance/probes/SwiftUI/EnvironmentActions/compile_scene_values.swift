// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private func conforms<Value: Comparable & Equatable & Hashable & Sendable & SendableMetatype>(_: Value.Type) {}

@MainActor
func probe_SwiftUI_EnvironmentActions_compile_scene_values(_ r: Recorder) {
    conforms(ScenePhase.self)
    let phases: [ScenePhase] = [.active, .inactive, .background]
    let less: (ScenePhase, ScenePhase) -> Bool = { $0 < $1 }
    let phase = { (values: inout EnvironmentValues) -> ScenePhase in
        values.scenePhase = .inactive
        return values.scenePhase
    }
    let motion = { (values: EnvironmentValues) -> Bool in values.accessibilityReduceMotion }
    let preferred = { (base: Color, scheme: ColorScheme?) in base.preferredColorScheme(scheme) }
    let none = { (base: Color) in base.preferredColorScheme(nil) }
    _ = (phases, less, phase, motion, preferred, none)
    r.record("compiles", true)
}
