// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_EventSubtype_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIEvent.EventSubtype? = { arg0 in UIEvent.EventSubtype(rawValue: arg0) }
    r.record("compiled", true)
}
