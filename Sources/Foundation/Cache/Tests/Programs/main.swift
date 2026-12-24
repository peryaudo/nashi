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

check(cache.object(forKey: key(1)) != nil, "read")
cache.countLimit = 3
cache.setObject(Value(4), forKey: key(4))
check(listener.evicted == [2] && cache.object(forKey: key(2)) == nil, "the least recently used goes")

let five = Value(5)
cache.setObject(five, forKey: key(3))
check(listener.evicted == [2, 3] && cache.object(forKey: key(3)) === five, "replacement")
cache.setObject(five, forKey: key(3))
check(listener.evicted == [2, 3], "the same object again")
cache.removeObject(forKey: key(1))
cache.removeObject(forKey: key(9))
check(listener.evicted == [2, 3, 1] && cache.object(forKey: key(1)) == nil, "removal")
listener.evicted = []
cache.removeAllObjects()
check(listener.evicted == [4, 5] && cache.object(forKey: key(4)) == nil, "remove all")

listener.evicted = []
for number in 1...3 { cache.setObject(Value(number), forKey: key(number), cost: number) }
cache.countLimit = 2
check(listener.evicted == [1], "a count limit lowered")
cache.totalCostLimit = 3
check(listener.evicted == [1, 2], "a cost limit lowered")
cache.countLimit = -1
check(cache.countLimit == 4294967295, "a negative count limit")
cache.totalCostLimit = -1
check(cache.totalCostLimit == -1, "a negative cost limit")
for number in 4...9 { cache.setObject(Value(number), forKey: key(number), cost: 100) }
check(listener.evicted == [1, 2], "negative limits")
cache.countLimit = 4_294_967_296
check(cache.countLimit == 0, "a count limit of 2 to the 32")
cache.countLimit = Int.max
check(cache.countLimit == 4294967295, "the largest count limit")
listener.evicted = []
cache.countLimit = 4_294_967_297
check(cache.countLimit == 1 && listener.evicted.count > 0 && cache.object(forKey: key(9)) != nil, "the low 32 bits of a count limit")
cache.countLimit = 0
cache.removeAllObjects()

listener.evicted = []
cache.totalCostLimit = 10
cache.setObject(Value(1), forKey: key(1), cost: 4)
cache.setObject(Value(2), forKey: key(2), cost: 6)
check(listener.evicted == [], "at the cost limit")
cache.setObject(Value(3), forKey: key(3), cost: 1)
check(listener.evicted == [1], "over the cost limit")
cache.setObject(Value(4), forKey: key(4), cost: -5)
check(listener.evicted == [1] && cache.object(forKey: key(4)) != nil, "a negative cost beside others")
cache.removeAllObjects()
listener.evicted = []
cache.setObject(Value(5), forKey: key(5), cost: -5)
check(listener.evicted == [5] && cache.object(forKey: key(5)) == nil, "a negative cost alone")
cache.totalCostLimit = Int.max
listener.evicted = []
cache.setObject(Value(6), forKey: key(6), cost: Int.max)
cache.setObject(Value(7), forKey: key(7), cost: Int.max)
check(listener.evicted == [6], "a sum above Int.max")

// The delegate may read what is not an object of the cache, and use another cache.
cache.removeAllObjects()
listener.evicted = []
cache.totalCostLimit = 0
let other = NSCache<NSString, Value>()
var told = false
listener.during = { teller in
    told = teller === cache && teller.name == "pictures" && teller.countLimit == 0
    other.setObject(Value(1), forKey: key(1))
    told = told && other.object(forKey: key(1)) != nil
}
cache.setObject(Value(1), forKey: key(1))
cache.removeObject(forKey: key(1))
check(listener.evicted == [1] && told, "during the call")
listener.during = { _ in }

// A cache tells its delegate of what it held when it is released.
listener.evicted = []
autoreleasepool {
    let released = NSCache<NSString, Value>()
    released.delegate = listener
    released.setObject(Value(8), forKey: key(8))
}
check(listener.evicted == [8], "release")

let silent = Silent()
cache.delegate = silent
cache.countLimit = 1
cache.setObject(Value(3), forKey: key(3))
cache.setObject(Value(4), forKey: key(4))
check(cache.object(forKey: key(3)) == nil, "a delegate without the method")
cache.delegate = nil

// Keys are kept, not copied, and found by equality; a changed key can still be evicted.
let mutable = NSMutableString(string: "a")
let byKey = NSCache<NSString, Value>()
byKey.setObject(Value(1), forKey: mutable)
check(byKey.object(forKey: "a" as NSString)?.number == 1, "equal key")
mutable.append("b")
check(byKey.object(forKey: "a" as NSString) == nil && byKey.object(forKey: mutable) == nil, "the key itself is kept")
byKey.delegate = listener
listener.evicted = []
byKey.countLimit = 1
byKey.setObject(Value(2), forKey: "c")
mutable.deleteCharacters(in: NSRange(location: 1, length: 1))
check(listener.evicted == [1] && byKey.object(forKey: "a" as NSString) == nil, "a changed key evicted")

// Run with an argument, the delegate uses the objects of its cache, which ends the process.
if CommandLine.arguments.count > 1 {
    let watched = NSCache<NSString, Value>()
    watched.delegate = listener
    watched.setObject(Value(1), forKey: key(1))
    let use = CommandLine.arguments[1]
    listener.during = { _ in
        switch use {
        case "read": _ = watched.object(forKey: key(1))
        case "set": watched.setObject(Value(2), forKey: key(2))
        case "remove": watched.removeObject(forKey: key(1))
        case "remove-all": watched.removeAllObjects()
        case "count-limit": watched.countLimit = 1
        case "cost-limit": watched.totalCostLimit = 1
        default: break
        }
    }
    watched.removeObject(forKey: key(1))
    print("returned")
}

print("\(failures) failures")
