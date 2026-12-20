// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_binding_unwrap_boundary(_ r: Recorder) {
    let empty: Binding<String>? = Binding(Binding<String?>.constant(nil))
    let present: Binding<String>? = Binding(Binding<String?>.constant(""))
    r.record("empty", empty == nil)
    r.record("present", present?.wrappedValue)
}
