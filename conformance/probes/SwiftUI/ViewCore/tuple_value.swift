// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_tuple_value(_ r: Recorder) {
    let tuple = TupleView((3, "leaf"))
    r.record("first", tuple.value.0)
    r.record("second", tuple.value.1)
}
