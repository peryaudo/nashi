// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_thread_context_stack(_ r: Recorder) {
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 20, height: 12), false, 1)
    defer { UIGraphicsEndImageContext() }
    let top = UIGraphicsGetCurrentContext()
    let ready = DispatchSemaphore(value: 0)
    let finish = DispatchSemaphore(value: 0)
    let done = DispatchSemaphore(value: 0)
    DispatchQueue.global().async {
        r.record("workerInitial", UIGraphicsGetCurrentContext() == nil)
        UIGraphicsBeginImageContextWithOptions(CGSize(width: 10, height: 8), false, 1)
        r.record("workerPushed", UIGraphicsGetCurrentContext() != nil)
        ready.signal()
        _ = finish.wait(timeout: .now() + 0.25)
        UIGraphicsEndImageContext()
        done.signal()
    }
    if ready.wait(timeout: .now() + 0.25) == .success {
        r.record("mainUnchanged", UIGraphicsGetCurrentContext() === top)
    }
    finish.signal()
    _ = done.wait(timeout: .now() + 0.25)
}
