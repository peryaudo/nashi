// SPDX-License-Identifier: Apache-2.0
// U11: whether each manual change is delivered when pairs close in opening order.
import Foundation
import ProbeKit

private final class Model: NSObject {
    var amountStorage = 12
    var countStorage = 3
    @objc var amount: Int { amountStorage }
    @objc var count: Int { countStorage }
}

private final class Observer: NSObject {
    var log: [String] = []

    override func observeValue(
        forKeyPath keyPath: String?, of object: Any?,
        change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?
    ) {
        let old = (change?[.oldKey] as? NSNumber)?.intValue
        let new = (change?[.newKey] as? NSNumber)?.intValue
        log.append("\(keyPath ?? "nil") \(old.map(String.init) ?? "absent") \(new.map(String.init) ?? "absent")")
    }
}

func probe_Foundation_KVO_u11_manual_pairs_closed_in_opening_order(_ r: Recorder) {
    let model = Model()
    let observer = Observer()
    model.addObserver(observer, forKeyPath: "amount", options: [.old, .new], context: nil)
    model.addObserver(observer, forKeyPath: "count", options: [.old, .new], context: nil)
    model.willChangeValue(forKey: "amount")
    model.willChangeValue(forKey: "count")
    model.amountStorage = 17
    model.countStorage = 8
    observer.log.append("before closing amount")
    model.didChangeValue(forKey: "amount")
    observer.log.append("before closing count")
    model.didChangeValue(forKey: "count")
    observer.log.append("after closing count")
    model.removeObserver(observer, forKeyPath: "count")
    model.removeObserver(observer, forKeyPath: "amount")
    r.record("log", observer.log)
}
