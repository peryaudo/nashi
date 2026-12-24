// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@Observable private final class Model {
    var name: String
    var other = 0
    init(_ name: String) { self.name = name }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_bindable_reassign_wrapped(_ r: Recorder) {
    let first = Model("first")
    let second = Model("second")
    var bound = Bindable(first)
    let before = bound.name
    bound.wrappedValue = second
    let after = bound.name
    r.record("wrappedIsSecond", bound.wrappedValue === second)
    r.record("beforeReads", before.wrappedValue)
    r.record("afterReads", after.wrappedValue)
    let projected = bound.projectedValue
    let copy = Bindable(projectedValue: projected)
    r.record("projectedSameObject", projected.wrappedValue === second)
    r.record("copySameObject", copy.wrappedValue === second)
    before.wrappedValue = "through-before"
    copy.name.wrappedValue = "through-copy"
    r.record("first", first.name)
    r.record("second", second.name)
}
