// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TouchResponderDelegate: UIResponder, UIApplicationDelegate {}
private final class TouchObjectDelegate: NSObject, UIApplicationDelegate {}

@MainActor
func probe_UIKit_TouchEvents_responder_application_delegate(_ r: Recorder) {
    let app = UIApplication.shared
    let previous = app.delegate
    defer { app.delegate = previous }
    let responder = TouchResponderDelegate()
    let object = TouchObjectDelegate()
    app.delegate = responder
    r.record("responder", app.next === responder)
    app.delegate = object
    r.record("object", app.next == nil)
    app.delegate = nil
    r.record("nil", app.next == nil)
}
