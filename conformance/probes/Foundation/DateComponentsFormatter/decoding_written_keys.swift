// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Writes the keys a formatter archive holds; archived under the formatter's class name.
private final class StandIn_decoding_written_keys: NSObject, NSCoding {
    override init() { super.init() }
    init?(coder: NSCoder) { return nil }
    func encode(with coder: NSCoder) {
        coder.encode(96, forKey: "NS.allowedUnits")
        coder.encode(3, forKey: "NS.unitsStyle")
        coder.encode(65536, forKey: "NS.zeroFormattingBehavior")
        coder.encode(2, forKey: "NS.maximumUnitCount")
        coder.encode(true, forKey: "NS.allowsFractionalUnits")
        coder.encode(true, forKey: "NS.collapsesLargestUnit")
        coder.encode(true, forKey: "NS.includesApproximationPhrase")
        coder.encode(true, forKey: "NS.includesTimeRemainingPhrase")
    }
}

func probe_Foundation_DateComponentsFormatter_decoding_written_keys(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("NSDateComponentsFormatter", for: StandIn_decoding_written_keys.self)
    archiver.encode(StandIn_decoding_written_keys(), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    var decoded: DateComponentsFormatter?
    if let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) {
        unarchiver.requiresSecureCoding = false
        decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? DateComponentsFormatter
    }
    r.record("decoded", decoded != nil)
    r.record("unitsStyle", decoded?.unitsStyle.rawValue)
    r.record("allowedUnits", decoded?.allowedUnits.rawValue)
    r.record("zeroBehavior", decoded?.zeroFormattingBehavior.rawValue)
    r.record("maximumUnitCount", decoded?.maximumUnitCount)
    r.record("fractional", decoded?.allowsFractionalUnits)
    r.record("collapses", decoded?.collapsesLargestUnit)
    r.record("approximation", decoded?.includesApproximationPhrase)
    r.record("remaining", decoded?.includesTimeRemainingPhrase)
    r.record("hasCalendar", decoded.map { $0.calendar != nil })
}
