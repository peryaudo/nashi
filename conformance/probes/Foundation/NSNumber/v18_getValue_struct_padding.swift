// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v18_getValue_struct_padding(_ r: Recorder) {
    func hex(_ bytes: [UInt8]) -> String {
        bytes.map { $0 < 16 ? "0" + String($0, radix: 16) : String($0, radix: 16) }.joined()
    }
    let source = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    defer { source.deallocate() }
    source.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
    source.storeBytes(of: Int32(7), toByteOffset: 0, as: Int32.self)
    source.storeBytes(of: Double(2.5), toByteOffset: 8, as: Double.self)
    let v = NSValue(bytes: UnsafeRawPointer(source), objCType: "{Q=id}")
    var buffer = [UInt8](repeating: 0xFF, count: 16)
    buffer.withUnsafeMutableBytes { v.getValue($0.baseAddress!) }
    r.record("bytes", hex(buffer))
}
