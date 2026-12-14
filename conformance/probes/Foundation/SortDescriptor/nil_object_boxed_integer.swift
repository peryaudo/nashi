// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Entry: NSObject {
    @objc dynamic var number: NSNumber?

    init(_ number: NSNumber?) {
        self.number = number
    }
}

func probe_Foundation_SortDescriptor_nil_object_boxed_integer(_ r: Recorder) {
    let missing = Entry(nil)
    let present = Entry(NSNumber(value: 7))
    for ascending in [true, false] {
        let source = NSSortDescriptor(key: "number", ascending: ascending, selector: NSSelectorFromString("compare:"))
        let label = ascending ? "forward" : "reverse"
        guard let descriptor = SortDescriptor(source, comparing: Entry.self) else {
            r.record(label, "selector rejected")
            continue
        }
        r.record(label, [
            descriptor.compare(missing, present).rawValue,
            descriptor.compare(present, missing).rawValue,
            descriptor.compare(missing, missing).rawValue
        ])
    }
}
