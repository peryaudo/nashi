// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SafeAreaInsets_compile_View_safeAreaPadding(_ r: Recorder) {
    let reference = {
        let _: any View = Color.clear.safeAreaPadding(EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
        let _: any View = Color.clear.safeAreaPadding()
        let _: any View = Color.clear.safeAreaPadding(.horizontal)
        let _: any View = Color.clear.safeAreaPadding(.top, 8)
        let _: any View = Color.clear.safeAreaPadding(.all, nil)
        let length: CGFloat = 8
        let _: any View = Color.clear.safeAreaPadding(length)
    }
    _ = reference
    r.record("compiles", true)
}
