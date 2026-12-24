// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Lifted: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let label: ButtonStyleConfiguration.Label = configuration.label
        let pressed: Bool = configuration.isPressed
        let role: ButtonRole? = configuration.role
        return label.opacity(pressed || role == nil ? 0.5 : 1)
    }
}

private struct Carried: PrimitiveButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let label: PrimitiveButtonStyleConfiguration.Label = configuration.label
        let role: ButtonRole? = configuration.role
        return VStack {
            label.opacity(role == nil ? 0.5 : 1)
            Button(configuration)
        }
        .onDisappear { configuration.trigger() }
    }
}

@MainActor
private func bodies<A: ButtonStyle, B: PrimitiveButtonStyle>(_: A.Type, _: B.Type) {
    let _: A.Body.Type = A.Body.self
    let _: B.Body.Type = B.Body.self
    let _: A.Configuration.Type = ButtonStyleConfiguration.self
    let _: B.Configuration.Type = PrimitiveButtonStyleConfiguration.self
}

@MainActor
private func requirementBody<V: View>(_ view: V) -> V.Body { view.body }

@MainActor
func probe_SwiftUI_Buttons_compile_custom_styles(_ r: Recorder) {
    let reference = { (plain: ButtonStyleConfiguration.Label, other: PrimitiveButtonStyleConfiguration.Label) in
        bodies(Lifted.self, Carried.self)
        let _: ButtonStyleConfiguration.Label.Body.Type = ButtonStyleConfiguration.Label.Body.self
        let _: PrimitiveButtonStyleConfiguration.Label.Body.Type = PrimitiveButtonStyleConfiguration.Label.Body.self
        _ = requirementBody(plain)
        _ = requirementBody(other)
        _ = Color.red.buttonStyle(Lifted())
        _ = Color.red.buttonStyle(Carried())
    }
    _ = reference
    r.record("compiles", true)
}
