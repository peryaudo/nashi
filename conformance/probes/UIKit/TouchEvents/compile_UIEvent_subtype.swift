// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_subtype(_ r: Recorder) {
    let _: (UIEvent) -> UIEvent.EventSubtype = { object in object.subtype }
    r.record("compiled", true)
}
