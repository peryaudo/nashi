// SPDX-License-Identifier: Apache-2.0
// The cache of docs/spec/Foundation/NSCacheLimits.md on the target; one line for each failed check.
import Foundation

var failures = 0
func check(_ condition: Bool, _ name: String, line: Int = #line) {
    if !condition {
        print("line \(line): \(name)")
        failures += 1
    }
}

final class Value: NSObject {
    let number: Int
    init(_ number: Int) { self.number = number }
}

final class Listener: NSObject, NSCacheDelegate {
    var evicted: [Int] = []
    var during: (NSCache<AnyObject, AnyObject>) -> Void = { _ in }
    func cache(_ cache: NSCache<AnyObject, AnyObject>, willEvictObject obj: Any) {
        evicted.append((obj as! Value).number)
        during(cache)
    }
}

final class Silent: NSObject, NSCacheDelegate {}

func key(_ number: Int) -> NSString { "key \(number)" as NSString }

let cache = NSCache<NSString, Value>()
check(cache.name == "" && cache.countLimit == 0 && cache.totalCostLimit == 0 && cache.delegate == nil, "defaults")
cache.name = "pictures"
check(cache.name == "pictures", "name")

let listener = Listener()
cache.delegate = listener
for number in 1...3 { cache.setObject(Value(number), forKey: key(number)) }
check((1...3).allSatisfy { cache.object(forKey: key($0))?.number == $0 } && listener.evicted == [], "no limit")

cache.countLimit = 3
cache.setObject(Value(4), forKey: key(4))
check(listener.evicted == [1] && cache.object(forKey: key(1)) == nil && cache.object(forKey: key(4))?.number == 4, "count limit")

cache.setObject(Value(5), forKey: key(3))
check(listener.evicted == [1, 3] && cache.object(forKey: key(3))?.number == 5, "replacement")
cache.removeObject(forKey: key(2))
cache.removeObject(forKey: key(9))
check(listener.evicted == [1, 3, 2] && cache.object(forKey: key(2)) == nil, "removal")
listener.evicted = []
cache.removeAllObjects()
check(listener.evicted == [4, 5] && cache.object(forKey: key(4)) == nil, "remove all")

listener.evicted = []
cache.countLimit = -1
cache.totalCostLimit = 10
cache.setObject(Value(1), forKey: key(1), cost: 4)
cache.setObject(Value(2), forKey: key(2), cost: 6)
cache.setObject(Value(3), forKey: key(3), cost: -100)
check(listener.evicted == [], "at the cost limit")
cache.setObject(Value(4), forKey: key(4), cost: 1)
check(listener.evicted == [1], "over the cost limit")
cache.setObject(Value(5), forKey: key(5), cost: Int.max)
check(listener.evicted == [1, 2, 3, 4, 5] && cache.object(forKey: key(5)) == nil, "one object over the limit")
cache.totalCostLimit = Int.max
listener.evicted = []
cache.setObject(Value(6), forKey: key(6), cost: Int.max)
cache.setObject(Value(7), forKey: key(7), cost: Int.max)
check(listener.evicted == [6], "a sum above Int.max")

// The delegate may use the cache again.
cache.removeAllObjects()
listener.evicted = []
cache.totalCostLimit = 0
cache.countLimit = 1
cache.setObject(Value(1), forKey: key(1))
var reentered = false
listener.during = { _ in
    if !reentered {
        reentered = true
        check(cache.object(forKey: key(1)) == nil, "gone before the delegate hears")
        cache.setObject(Value(3), forKey: key(3))
    }
}
cache.setObject(Value(2), forKey: key(2))
check(listener.evicted == [1, 2] && cache.object(forKey: key(3))?.number == 3, "reentrant set")

let silent = Silent()
cache.delegate = silent
cache.setObject(Value(4), forKey: key(4))
check(cache.object(forKey: key(3)) == nil, "a delegate without the method")
cache.delegate = nil

// Keys are kept, not copied, and found by equality.
let mutable = NSMutableString(string: "a")
let byKey = NSCache<NSString, Value>()
byKey.setObject(Value(1), forKey: mutable)
check(byKey.object(forKey: "a" as NSString)?.number == 1, "equal key")
mutable.append("b")
check(byKey.object(forKey: "a" as NSString) == nil, "the key itself is kept")

print("\(failures) failures")
