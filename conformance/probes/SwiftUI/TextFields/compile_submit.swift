// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_TextFields_compile_submit(_ r: Recorder) {
    func reference(_ view: Text) -> some View {
        let labels: [SubmitLabel] = [.continue, .done, .go, .join, .next, .return, .route, .search, .send]
        let triggers: SubmitTriggers = [.text, .search]
        _ = SubmitTriggers(rawValue: 0)
        return view.submitLabel(labels[0]).onSubmit {}.onSubmit(of: triggers) {}
    }
    _ = reference
    r.record("compiles", true)
}
