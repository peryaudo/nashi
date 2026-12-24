// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Buttons_compile_members(_ r: Recorder) {
    let reference = { @MainActor (title: String, configuration: PrimitiveButtonStyleConfiguration) in
        let _: [ButtonRole] = [.cancel, .destructive, .close, .confirm]
        let _: [ButtonBorderShape] = [.automatic, .capsule, .circle, .roundedRectangle, .roundedRectangle(radius: 4)]
        let _: [ControlSize] = [.mini, .small, .regular, .large, .extraLarge]
        let _: [ControlSize] = ControlSize.allCases
        var values = EnvironmentValues()
        values.controlSize = .small
        let _: ControlSize = values.controlSize
        _ = DefaultButtonStyle()
        _ = PlainButtonStyle()
        _ = BorderlessButtonStyle()
        _ = BorderedButtonStyle()
        _ = BorderedProminentButtonStyle()
        _ = DefaultButtonStyle().makeBody(configuration: configuration)
        _ = PlainButtonStyle().makeBody(configuration: configuration)
        _ = BorderlessButtonStyle().makeBody(configuration: configuration)
        _ = BorderedButtonStyle().makeBody(configuration: configuration)
        _ = BorderedProminentButtonStyle().makeBody(configuration: configuration)
        let _: Button<Color> = Button(role: .cancel, action: {}) { Color.red }
        let _: Button<Color> = Button(role: nil, action: {}) { Color.red }
        let _: Button<Text> = Button("Literal", action: {})
        let _: Button<Text> = Button(title, action: {})
        let _: Button<Text> = Button("Literal", role: .destructive, action: {})
        let _: Button<Text> = Button(title, role: nil, action: {})
        _ = Button(configuration)
        _ = Color.red.buttonStyle(.automatic)
        _ = Color.red.buttonStyle(.plain)
        _ = Color.red.buttonStyle(.borderless)
        _ = Color.red.buttonStyle(.bordered)
        _ = Color.red.buttonStyle(.borderedProminent)
        _ = Color.red.buttonBorderShape(.capsule)
        _ = Color.red.controlSize(.mini)
    }
    _ = reference
    r.record("compiles", true)
}
