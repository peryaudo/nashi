// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_Label_init_titleKey_systemImage(_ r: Recorder) {
    let reference = {
        let key: LocalizedStringKey = "a"
        let _: Label<Text, Image> = Label(key, systemImage: "trash")
    }
    _ = reference
    r.record("compiles", true)
}
