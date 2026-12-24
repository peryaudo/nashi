// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@Observable private final class Ticket: Identifiable {
    let id: String
    init(_ id: String) { self.id = id }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_wrapper_identity_follows_object(_ r: Recorder) {
    var wrapper = Bindable(Ticket("alpha"))
    r.record("first", wrapper.id)
    wrapper.wrappedValue = Ticket("beta")
    r.record("second", wrapper.id)
    let copy = Bindable(projectedValue: wrapper.projectedValue)
    r.record("copy", copy.id)
}
