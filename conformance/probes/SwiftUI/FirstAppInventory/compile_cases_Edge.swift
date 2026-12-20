// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_cases_Edge(_ r: Recorder) {
    func reference(_ edge: Edge) {
        switch edge {
        case .top, .leading, .bottom, .trailing: break
        }
    }
    r.record("allCasesType", String(describing: Edge.AllCases.self))
}
