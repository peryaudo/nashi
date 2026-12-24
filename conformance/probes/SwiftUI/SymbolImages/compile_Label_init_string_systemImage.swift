// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_Label_init_string_systemImage(_ r: Recorder) {
    let reference = {
        let title = String("a")
        let _: Label<Text, Image> = Label(title, systemImage: "trash")
        let _: Label<Text, Image> = Label(title.prefix(1), systemImage: "trash")
    }
    _ = reference
    r.record("compiles", true)
}
