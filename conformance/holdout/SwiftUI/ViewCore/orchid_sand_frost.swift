// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_orchid_sand_frost(_ r: Recorder) {
    let state = State(wrappedValue: 12)
    r.record("initial", state.wrappedValue)
    state.wrappedValue = 6
    r.record("after", state.wrappedValue)
    state.projectedValue.wrappedValue = 17
    r.record("projected", state.projectedValue.wrappedValue)
    let optional = State<String?>()
    r.record("optionalInitial", optional.wrappedValue)
}
