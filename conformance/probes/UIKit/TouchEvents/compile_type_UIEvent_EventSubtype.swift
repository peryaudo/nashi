// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UIEvent_EventSubtype(_ r: Recorder) {
    let _: UIEvent.EventSubtype.Type = UIEvent.EventSubtype.self
    r.record("compiled", true)
}
