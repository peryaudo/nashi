// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UIEvent_EventType(_ r: Recorder) {
    let _: UIEvent.EventType.Type = UIEvent.EventType.self
    r.record("compiled", true)
}
