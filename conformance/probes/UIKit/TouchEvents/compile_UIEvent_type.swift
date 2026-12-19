// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_type(_ r: Recorder) {
    let _: (UIEvent) -> UIEvent.EventType = { object in object.type }
    r.record("compiled", true)
}
