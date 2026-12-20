// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_compile_Spacer_minLength(_ r: Recorder) {
    let reference = {
        let _: CGFloat? = Spacer().minLength
    }
    _ = reference
    r.record("compiles", true)
}
