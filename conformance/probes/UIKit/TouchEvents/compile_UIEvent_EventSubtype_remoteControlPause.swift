// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_EventSubtype_remoteControlPause(_ r: Recorder) {
    let _: () -> UIEvent.EventSubtype = { UIEvent.EventSubtype.remoteControlPause }
    r.record("compiled", true)
}
