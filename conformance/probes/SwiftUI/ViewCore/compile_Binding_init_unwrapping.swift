// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_Binding_init_unwrapping(_ r: Recorder) {
    let reference = {
        let _: Binding<Int>? = Binding(Binding<Int?>.constant(1))
    }
    _ = reference
    r.record("compiles", true)
}
