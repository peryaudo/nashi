// SPDX-License-Identifier: Apache-2.0
// Compile probe of the SwiftUI attribute scope.
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TextContents_compile_attribute_scope(_ r: Recorder) {
    let reference = {

        let _: KeyPath<AttributeScopes, AttributeScopes.SwiftUIAttributes.Type> = \AttributeScopes.swiftUI
        var string = AttributedString("a")
        string.font = Font.body
        string.foregroundColor = Color.red
        string.backgroundColor = Color.blue
        string.strikethroughStyle = Text.LineStyle.single
        string.underlineStyle = Text.LineStyle.single
        string.kern = 1
        string.tracking = 1
        string.baselineOffset = 1
        let _: Font? = string.font
        let _: Color? = string.foregroundColor
        let _: CGFloat? = string.kern
    }
    _ = reference
    r.record("compiles", true)
}
