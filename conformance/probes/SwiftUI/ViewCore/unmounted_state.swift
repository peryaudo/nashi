// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_unmounted_state(_ r: Recorder) {
    let state = State(wrappedValue: 5)
    r.record("initial", state.wrappedValue)
    state.wrappedValue = 8
    r.record("after", state.wrappedValue)
    state.projectedValue.wrappedValue = 11
    r.record("projected", state.projectedValue.wrappedValue)
    let optional = State<Int?>()
    r.record("optionalInitial", optional.wrappedValue)
}
