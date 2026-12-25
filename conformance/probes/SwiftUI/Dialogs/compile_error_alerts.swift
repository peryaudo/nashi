// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private struct Failure: LocalizedError {
    let code: String
    var errorDescription: String? { code }
}

@MainActor
func probe_SwiftUI_Dialogs_compile_error_alerts(_ r: Recorder) {
    let plain = { (base: Color, shown: Binding<Bool>, failure: Failure?) in
        base.alert(isPresented: shown, error: failure) { Button("OK") {} }
    }
    let full = { (base: Color, shown: Binding<Bool>, failure: Failure?) in
        base.alert(isPresented: shown, error: failure, actions: { (e: Failure) in Button(e.code) {} },
                   message: { (e: Failure) in Text(e.code) })
    }
    _ = (plain, full)
    r.record("compiles", true)
}
