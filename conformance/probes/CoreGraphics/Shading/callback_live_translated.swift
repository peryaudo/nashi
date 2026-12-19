// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_callback_live_translated(_ r: Recorder) {
    final class State {
        let lock = NSLock()
        var called = false
        var color: CGFloat = 0.2
    }
    let state = State()
    let info = Unmanaged.passUnretained(state).toOpaque()
    defer { withExtendedLifetime(state) {} }
    var callbacks = CGFunctionCallbacks(version: 0, evaluate: { info, input, output in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.lock.lock()
        state.called = true
        output[0] = state.color
        output[1] = input[0]
        output[2] = 0
        output[3] = 1
        state.lock.unlock()
    }, releaseInfo: nil)
    guard let function = CGFunction(info: info, domainDimension: 1, domain: [0, 1], rangeDimension: 4, range: nil, callbacks: &callbacks) else { r.record("functionCreated", false); return }
    func stage(_ key: String) {
        state.lock.lock()
        r.record(key, state.called)
        state.called = false
        state.lock.unlock()
    }
    stage("functionCreation")
    guard let shading = CGShading(axialSpace: CGColorSpaceCreateDeviceRGB(), start: CGPoint(x: 16, y: 32), end: CGPoint(x: 48, y: 32), function: function, extendStart: false, extendEnd: false) else { r.record("shadingCreated", false); return }
    stage("shadingCreation")
    func sample(_ data: UnsafeMutableRawPointer?, key: String) {
        guard let data else {
            r.record(key + "DataAvailable", false)
            return
        }
        let buffer = UnsafeRawBufferPointer(start: data, count: 64 * 64 * 4)
        let points = [(12, 32), (28, 32), (38, 32), (44, 32), (56, 32)]
        let samples = points.map { x, y in
            let offset = ((63 - y) * 64 + x) * 4
            return (0..<4).map { Double(buffer[offset + $0]) / 255 }
        }
        r.record(key, samples, as: .sample)
    }
    var firstBytes = [UInt8](repeating: 0, count: 64 * 64 * 4)
    var secondBytes = [UInt8](repeating: 0, count: 64 * 64 * 4)
    firstBytes.withUnsafeMutableBytes { firstBuffer in
        secondBytes.withUnsafeMutableBytes { secondBuffer in
            let firstContext = CGContext(data: firstBuffer.baseAddress, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            firstContext.drawShading(shading)
            stage("firstDrawing")
            sample(firstBuffer.baseAddress, key: "firstSamples")
            stage("firstRead")
            state.lock.lock()
            state.color = 0.8
            state.lock.unlock()
            let secondContext = CGContext(data: secondBuffer.baseAddress, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            secondContext.translateBy(x: 4, y: 0)
            secondContext.drawShading(shading)
            stage("secondDrawing")
            sample(secondBuffer.baseAddress, key: "secondSamples")
            stage("secondRead")
            withExtendedLifetime(firstContext) {}
            withExtendedLifetime(secondContext) {}
        }
    }
}
