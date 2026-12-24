// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Buttons_compile_types(_ r: Recorder) {
    let types: [Any.Type] = [
        ButtonRole.self, ButtonBorderShape.self, ControlSize.self,
        ButtonStyleConfiguration.self, PrimitiveButtonStyleConfiguration.self,
        DefaultButtonStyle.self, PlainButtonStyle.self, BorderlessButtonStyle.self,
        BorderedButtonStyle.self, BorderedProminentButtonStyle.self
    ]
    let generic = { (style: any ButtonStyle, primitive: any PrimitiveButtonStyle) in
        _ = style
        _ = primitive
    }
    _ = types
    _ = generic
    r.record("compiles", true)
}
