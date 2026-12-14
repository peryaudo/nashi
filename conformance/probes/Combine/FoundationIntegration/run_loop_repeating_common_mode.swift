// SPDX-License-Identifier: Apache-2.0
// Spec memo R25.
import Foundation
import CoreFoundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_repeating_common_mode(_ r: Recorder) {
    final class Marks: @unchecked Sendable {
        private let lock = NSLock()
        private var fired = false
        var didFire: Bool { lock.withLock { fired } }
        func set() { lock.withLock { fired = true } }
    }

    let loop = RunLoop.main
    let modeName = "nashi-combine-repeating-common"
    let mode = RunLoop.Mode(modeName)
    let cfModeName = modeName.withCString {
        CFStringCreateWithCString(nil, $0, CFStringBuiltInEncodings.UTF8.rawValue)!
    }
    #if canImport(Darwin)
    CFRunLoopAddCommonMode(CFRunLoopGetCurrent(), CFRunLoopMode(rawValue: cfModeName))
    #else
    CFRunLoopAddCommonMode(CFRunLoopGetCurrent(), cfModeName)
    #endif

    let keepAlive = Timer(fire: .distantFuture, interval: 0, repeats: false) { _ in }
    loop.add(keepAlive, forMode: mode)
    defer { keepAlive.invalidate() }

    let marks = Marks()
    let link = loop.schedule(after: loop.now.advanced(by: .milliseconds(20)),
                             interval: .milliseconds(40), tolerance: .zero, options: nil) { marks.set() }
    defer { link.cancel() }
    _ = loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.15))
    r.record("ran in custom common mode", marks.didFire)
    r.record("ran by end of default-mode turn",
             ProbeRunLoop.run(until: { marks.didFire }, timeout: 0.15))
}
