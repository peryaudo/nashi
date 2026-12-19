// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_release_retained_drawn(_ r: Recorder) {
    final class State {
        let lock = NSLock()
        var released = 0
        var matched = false
        var expected: UnsafeMutableRawPointer?
    }
    let state = State()
    let info = Unmanaged.passUnretained(state).toOpaque()
    state.expected = info
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: { _, input, output in
        output[0] = input[0]
        output[1] = 0
        output[2] = 0
        output[3] = 1
    }, releaseInfo: { info in
        guard let info else { return }
        let state = Unmanaged<State>.fromOpaque(info).takeUnretainedValue()
        state.lock.lock()
        state.released += 1
        state.matched = info == state.expected
        state.lock.unlock()
    })
    func record(_ key: String) {
        state.lock.lock()
        r.record(key, state.released)
        r.record(key + "Matched", state.matched)
        state.lock.unlock()
    }
    defer { withExtendedLifetime(state) {} }
    var function = CGFunction(info: info, domainDimension: 1, domain: [0, 1], rangeDimension: 4, range: nil, callbacks: &callbacks)
    r.record("created", function != nil)
    guard function != nil else { return }
    var shading = CGShading(axialSpace: CGColorSpaceCreateDeviceRGB(), start: CGPoint(x: 16, y: 32), end: CGPoint(x: 48, y: 32), function: function!, extendStart: false, extendEnd: false)
    r.record("shadingCreated", shading != nil)
    function = nil
    record("functionDropped")
    let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    if let shading { context.drawShading(shading) }
    shading = nil
    record("shadingDropped")
    withExtendedLifetime(context) {}
}
