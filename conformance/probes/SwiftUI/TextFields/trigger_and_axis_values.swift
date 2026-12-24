// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_TextFields_trigger_and_axis_values(_ r: Recorder) {
    r.record("rawType", String(describing: SubmitTriggers.RawValue.self))
    r.record("text", SubmitTriggers.text.rawValue)
    r.record("search", SubmitTriggers.search.rawValue)
    r.record("textContainsSearch", SubmitTriggers.text.contains(.search))
    r.record("union", SubmitTriggers([.text, .search]).rawValue)
    r.record("axes", Axis.allCases.map { $0.description })
    r.record("distinct", Axis.horizontal != Axis.vertical)
}
