// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_marigold_cottage_ledger(_ r: Recorder) {
    final class State {
        let lock = NSLock()
        var minimum: CGFloat = .infinity
        var maximum: CGFloat = -.infinity
        var called = false
        var sameThread = true
        var color: CGFloat = 0.2
        let origin = Thread.current
    }
    let state = State()
    let info = Unmanaged.passUnretained(state).toOpaque()
    defer { withExtendedLifetime(state) {} }
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: { info, input, output in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.lock.lock()
        state.called = true
        state.minimum = min(state.minimum, input[0])
        state.maximum = max(state.maximum, input[0])
        state.sameThread = state.sameThread && Thread.current === state.origin
        output[0] = state.color
        output[1] = input[0]
        output[2] = 0
        output[3] = 1
        state.lock.unlock()
    }, releaseInfo: nil)
    guard let function = CGFunction(info: info, domainDimension: 1, domain: [0, 1], rangeDimension: 4, range: nil, callbacks: &callbacks) else { r.record("functionCreated", false); return }
    guard let shading = CGShading(axialSpace: CGColorSpaceCreateDeviceRGB(), start: CGPoint(x: 12, y: 32), end: CGPoint(x: 52, y: 32), function: function, extendStart: false, extendEnd: false) else { r.record("shadingCreated", false); return }
    func paint(_ key: String, scaled: Bool = false) {
        var bytes = [UInt8](repeating: 0, count: 64 * 64 * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            if scaled { context.scaleBy(x: 2, y: 1) }
            context.drawShading(shading)
            let samples = [20, 28, 38, 46, 56].map { x in
                let offset = (31 * 64 + x) * 4
                return (0..<4).map { Double(buffer[offset + $0]) / 255 }
            }
            r.record(key, samples, as: .sample)
        }
    }
    paint("first")
    state.lock.lock()
    state.color = 0.65
    state.lock.unlock()
    paint("second")
}
