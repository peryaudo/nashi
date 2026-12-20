// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_compile_View_padding_insets(_ r: Recorder) {
    let reference = {
        let _: any View = Color.clear.padding(EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
    }
    _ = reference
    r.record("compiles", true)
}
