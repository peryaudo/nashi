// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_Label_body(_ r: Recorder) {
    let reference = {
        @MainActor func body(of label: Label<Text, Image>) {
            let _: Label<Text, Image>.Body = label.body
        }
    }
    _ = reference
    r.record("compiles", true)
}
