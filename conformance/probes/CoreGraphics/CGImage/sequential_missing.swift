// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_sequential_missing(_ r: Recorder) {
    final class State {
        var log: [String] = []
        var offset = 0
    }
    let state = State()
    let info = Unmanaged.passUnretained(state).toOpaque()
    let get: CGDataProviderGetBytesCallback = { info, buffer, count in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.log.append("get")
        state.log.append(String(count))
        let n = min(count, 8 - state.offset)
        for i in 0..<n { buffer.assumingMemoryBound(to: UInt8.self)[i] = UInt8(state.offset + i + 10) }
        state.offset += n
        return n
    }
    var callbacks = CGDataProviderSequentialCallbacks(version: 0, getBytes: nil, skipForward: { info, count in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.log.append("skip")
        let n = min(count, off_t(8 - state.offset))
        state.offset += Int(n)
        return n
    }, rewind: { info in
        let state = Unmanaged<State>.fromOpaque(info!).takeUnretainedValue()
        state.log.append("rewind")
        state.offset = 0
    }, releaseInfo: { info in
        Unmanaged<State>.fromOpaque(info!).takeUnretainedValue().log.append("release")
    })
    autoreleasepool {
        var provider = CGDataProvider(sequentialInfo: info, callbacks: &callbacks)
        r.record("exists", provider != nil)
        r.record("infoMatches", provider?.info == info)
        r.record("creation", state.log)
        r.record("first", provider?.data.map { Array($0 as Data) })
        r.record("firstLog", state.log)
        r.record("second", provider?.data.map { Array($0 as Data) })
        provider = nil
        r.record("providerGone", state.log)
    }
    r.record("afterPool", state.log)
    withExtendedLifetime(state) {}
}
