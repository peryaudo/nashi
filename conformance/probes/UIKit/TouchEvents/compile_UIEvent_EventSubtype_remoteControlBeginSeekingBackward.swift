// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_EventSubtype_remoteControlBeginSeekingBackward(_ r: Recorder) {
    let _: () -> UIEvent.EventSubtype = { UIEvent.EventSubtype.remoteControlBeginSeekingBackward }
    r.record("compiled", true)
}
