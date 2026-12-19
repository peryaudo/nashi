// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_EventSubtype_remoteControlEndSeekingBackward(_ r: Recorder) {
    let _: () -> UIEvent.EventSubtype = { UIEvent.EventSubtype.remoteControlEndSeekingBackward }
    r.record("compiled", true)
}
