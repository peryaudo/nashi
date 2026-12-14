// SPDX-License-Identifier: Apache-2.0
// The typed keyed values a formatter with every setting changed writes to a coder.
import Foundation
import ProbeKit

private final class Enc: NSCoder {
    var log: [String] = []
    let keyed: Bool
    init(keyed: Bool) { self.keyed = keyed; super.init() }
    override var allowsKeyedCoding: Bool { keyed }
    override func encode(_ value: Int, forKey key: String) { log.append("Int \(key) \(value)") }
    override func encode(_ value: Int32, forKey key: String) { log.append("Int32 \(key) \(value)") }
    override func encode(_ value: Int64, forKey key: String) { log.append("Int64 \(key) \(value)") }
    override func encode(_ value: Bool, forKey key: String) { log.append("Bool \(key) \(value)") }
    override func encode(_ value: Float, forKey key: String) { log.append("Float \(key)") }
    override func encode(_ value: Double, forKey key: String) { log.append("Double \(key)") }
    override func encode(_ object: Any?, forKey key: String) { log.append("object \(key)") }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { log.append("conditional \(key)") }
    override func encode(_ object: Any?) { log.append("unkeyed object") }
    override func encode(_ data: Data) { log.append("unkeyed data") }
    override func encodeBytes(_ bytes: UnsafeRawPointer?, length: Int) { log.append("unkeyed bytes \(length)") }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("unkeyed value " + String(cString: type))
    }
}

func probe_Foundation_ByteCountFormatter_coder_encode_keyed_changed(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.formattingContext = .standalone
    f.countStyle = .binary
    f.allowsNonnumericFormatting = false
    f.includesActualByteCount = true
    f.isAdaptive = false
    f.allowedUnits = [.useKB, .useMB]
    f.includesCount = false
    f.includesUnit = false
    f.zeroPadsFractionDigits = true
    let coder = Enc(keyed: true)
    f.encode(with: coder)
    r.record("log", coder.log.sorted())
}
