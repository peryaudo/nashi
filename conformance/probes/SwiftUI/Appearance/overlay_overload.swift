// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_Appearance_overlay_overload(_ r: Recorder) {
    r.record("same", type(of: Color.red.overlay(Color.blue)) == type(of: Color.red.overlay(Color.blue, alignment: .center)))
}
