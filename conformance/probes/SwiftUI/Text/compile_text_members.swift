// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_Text_compile_text_members(_ r: Recorder) {
    let reference = {
        let _: Text = Text(verbatim: "sample").font(.title2).bold()
        let _: Text = Text("sample").fontWeight(.regular)
        let _: Font = Font.largeTitle.bold().weight(.semibold)
        let _: Font = .title3
        let _: Font = .body
        let _: Font = .custom("BIZUDGothic-Regular", fixedSize: 20)
        let _: Font.Weight = .bold
        let _: any View = Color.clear.font(.body).multilineTextAlignment(.trailing)
        var values = EnvironmentValues()
        values.font = .body
        values.multilineTextAlignment = .center
        let _: Font? = values.font
        let _: TextAlignment = values.multilineTextAlignment
    }
    _ = reference
    r.record("compiles", true)
}
