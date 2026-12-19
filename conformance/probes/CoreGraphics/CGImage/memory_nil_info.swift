// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_memory_nil_info(_ r: Recorder) {
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 4, alignment: 8)
    for i in 0..<4 { memory.assumingMemoryBound(to: UInt8.self)[i] = UInt8(i + 31) }
    autoreleasepool {
        let provider = CGDataProvider(dataInfo: nil, data: memory, size: 4, releaseData: { _, _, _ in })
        r.record("exists", provider != nil)
        r.record("infoNil", provider?.info == nil)
        r.record("bytes", provider?.data.map { Array($0 as Data) })
    }
    memory.deallocate()
}
