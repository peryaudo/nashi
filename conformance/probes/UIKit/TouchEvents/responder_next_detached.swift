// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_responder_next_detached(_ r: Recorder) {
    let responder = UIResponder()
    let view = UIView()
    let child = UIView()
    let controller = UIViewController()
    let window = UIWindow()
    r.record("responder", responder.next == nil)
    r.record("view", view.next == nil)
    view.addSubview(child)
    r.record("parent", child.next === view)
    r.record("unloadedBefore", controller.isViewLoaded)
    r.record("unloadedNext", controller.next == nil)
    r.record("unloadedAfter", controller.isViewLoaded)
    controller.view = view
    r.record("controllerNext", controller.next == nil)
    r.record("rootNext", view.next === controller)
    r.record("windowNext", window.next == nil)
    r.record("windowApp", window.next === UIApplication.shared)
}
