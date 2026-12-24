// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_Label_init_title_icon(_ r: Recorder) {
    let reference = {
        let _: Label<Text, Color> = Label(title: { Text("a") }, icon: { Color.red })
    }
    _ = reference
    r.record("compiles", true)
}
