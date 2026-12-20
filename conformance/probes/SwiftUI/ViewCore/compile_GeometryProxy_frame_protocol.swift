// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_GeometryProxy_frame_protocol(_ r: Recorder) {
    let reference = {
        let _: (GeometryProxy) -> CGRect = { $0.frame(in: GlobalCoordinateSpace()) }
    }
    _ = reference
    r.record("compiles", true)
}
