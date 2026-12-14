// SPDX-License-Identifier: Apache-2.0
// The keys init?(coder:) reads from a keyed coder that holds no value.
import Foundation
import ProbeKit

private final class Dec: NSCoder {
    var log: [String] = []
    let keyed: Bool
    init(keyed: Bool) { self.keyed = keyed; super.init() }
    override var allowsKeyedCoding: Bool { keyed }
    override func failWithError(_ error: any Error) { log.append("failWithError") }
    override func containsValue(forKey key: String) -> Bool { log.append("contains \(key)"); return false }
    override func decodeObject(forKey key: String) -> Any? { log.append("object \(key)"); return nil }
    override func decodeBool(forKey key: String) -> Bool { log.append("Bool \(key)"); return false }
    override func decodeInteger(forKey key: String) -> Int { log.append("Int \(key)"); return 0 }
    override func decodeInt32(forKey key: String) -> Int32 { log.append("Int32 \(key)"); return 0 }
    override func decodeInt64(forKey key: String) -> Int64 { log.append("Int64 \(key)"); return 0 }
    override func decodeObject() -> Any? { log.append("unkeyed object"); return nil }
    override func decodeData() -> Data? { log.append("unkeyed data"); return nil }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        let name = String(cString: type)
        log.append("unkeyed value " + name)
        let size: Int
        switch name {
        case "c", "C", "B": size = 1
        case "s", "S": size = 2
        case "i", "I", "f": size = 4
        default: size = 8
        }
        data.initializeMemory(as: UInt8.self, repeating: 0, count: size)
    }
}

func probe_Foundation_ByteCountFormatter_coder_decode_keyed_empty(_ r: Recorder) {
    let coder = Dec(keyed: true)
    let made = ByteCountFormatter(coder: coder)
    r.record("nil", made == nil)
    r.record("requests", coder.log.sorted())
    guard let f = made else { return }
    r.record("properties", [String(f.formattingContext.rawValue), String(f.countStyle.rawValue), String(f.allowsNonnumericFormatting), String(f.includesActualByteCount), String(f.isAdaptive), String(f.allowedUnits.rawValue), String(f.includesCount), String(f.includesUnit), String(f.zeroPadsFractionDigits)])
}
