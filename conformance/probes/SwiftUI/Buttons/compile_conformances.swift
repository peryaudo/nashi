// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func requireEquatable<T: Equatable>(_: T.Type) {}
private func requireSendable<T: Sendable>(_: T.Type) {}
private func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
private func requireHashable<T: Hashable>(_: T.Type) {}
private func requireComparable<T: Comparable>(_: T.Type) {}
private func requireCases<T: CaseIterable>(_: T.Type) {}
@MainActor private func requireView<T: View>(_: T.Type) {}
@MainActor private func requirePrimitive<T: PrimitiveButtonStyle>(_: T.Type) {}

@MainActor
func probe_SwiftUI_Buttons_compile_conformances(_ r: Recorder) {
    let reference = { @MainActor in
        requireEquatable(ButtonRole.self)
        requireSendable(ButtonRole.self)
        requireSendableMetatype(ButtonRole.self)
        requireEquatable(ButtonBorderShape.self)
        requireSendable(ButtonBorderShape.self)
        requireSendableMetatype(ButtonBorderShape.self)
        requireCases(ControlSize.self)
        requireComparable(ControlSize.self)
        requireEquatable(ControlSize.self)
        requireHashable(ControlSize.self)
        requireSendable(ControlSize.self)
        requireSendableMetatype(ControlSize.self)
        requireView(ButtonStyleConfiguration.Label.self)
        requireView(PrimitiveButtonStyleConfiguration.Label.self)
        requirePrimitive(DefaultButtonStyle.self)
        requirePrimitive(PlainButtonStyle.self)
        requirePrimitive(BorderlessButtonStyle.self)
        requirePrimitive(BorderedButtonStyle.self)
        requirePrimitive(BorderedProminentButtonStyle.self)
    }
    _ = reference
    r.record("compiles", true)
}
