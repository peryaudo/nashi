// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct NilKey: PreferenceKey {
    static func reduce(value: inout Int?, nextValue: () -> Int?) {}
}

@MainActor
func probe_SwiftUI_ViewCore_compile_PreferenceKey_defaultValue_nil(_ r: Recorder) {
    let reference = {
        let _: Int? = NilKey.defaultValue
    }
    _ = reference
    r.record("compiles", true)
}
