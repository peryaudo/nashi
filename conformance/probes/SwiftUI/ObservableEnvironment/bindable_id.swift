// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@Observable private final class Numbered: Identifiable {
    var id = 41
}

@Observable private final class Referenced: Identifiable {}

@MainActor
func probe_SwiftUI_ObservableEnvironment_bindable_id(_ r: Recorder) {
    let numbered = Numbered()
    let bound = Bindable(numbered)
    r.record("first", bound.id)
    numbered.id = 42
    r.record("afterChange", bound.id)
    let referenced = Referenced()
    r.record("objectIdentifierMatches", Bindable(referenced).id == referenced.id)
    var reassigned = Bindable(numbered)
    let other = Numbered()
    other.id = 9
    reassigned.wrappedValue = other
    r.record("reassigned", reassigned.id)
}
