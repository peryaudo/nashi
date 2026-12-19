// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_provider_memory_0_true(_ r: Recorder) {
    final class State {
        var calls = 0
        var size = -1
        var same = false
        let memory = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
        deinit { memory.deallocate() }
    }
    let state = State()
    let bytes = state.memory.assumingMemoryBound(to: UInt8.self)
    for i in 0..<8 { bytes[i] = UInt8(i + 1) }
    let info = Unmanaged.passUnretained(state).toOpaque()
    autoreleasepool {
        var provider = CGDataProvider(dataInfo: info, data: state.memory, size: 0, releaseData: { info, data, size in
            let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
            state.calls += 1
            state.size = size
            state.same = data == UnsafeRawPointer(state.memory)
        })
        r.record("exists", provider != nil)
        r.record("infoMatches", provider?.info == info)
        let earlier = provider?.data.map { Array($0 as Data) }
        bytes[0] = 99
        r.record("after", provider?.data.map { Array($0 as Data) })
        r.record("beforeRelease", state.calls)
        provider = nil
        r.record("release", [state.calls, state.size])
        r.record("pointerMatches", state.same)
        r.record("earlier", earlier)
    }
    r.record("afterPool", state.calls)
    r.record("afterPoolSize", state.calls > 0 ? state.size : nil)
    r.record("afterPoolPointerMatches", state.calls > 0 ? state.same : nil)
    withExtendedLifetime(state) {}
}
