// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_SymbolImages_compile_Label_body(_ r: Recorder) {
    let reference: @MainActor (Label<Text, Image>) -> Void = { value in _ = value.body }
    _ = reference
    r.record("compiles", true)
}
