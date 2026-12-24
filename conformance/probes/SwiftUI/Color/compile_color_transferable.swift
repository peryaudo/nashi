// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_compile_color_transferable(_ r: Recorder) {
    func need<T: Transferable>(_: T.Type) {}
    need(Color.self)
    let reference = { _ = Color.transferRepresentation }
    _ = reference
    r.record("compiles", true)
}
