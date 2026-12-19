// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_EventType_touches(_ r: Recorder) {
    let _: () -> UIEvent.EventType = { UIEvent.EventType.touches }
    r.record("compiled", true)
}
