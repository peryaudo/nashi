// SPDX-License-Identifier: Apache-2.0
// CFData and CFMutableData as the objects NSData, NSMutableData and Data bridge to, and what a
// data provider made of one reads.
import CoreFoundation
import CoreGraphics
import Foundation

var checks = 0
func check(_ holds: Bool, _ name: String) {
    precondition(holds, name)
    checks += 1
}

let source = NSMutableData(data: Data([1, 2, 3, 4]))
let object = source as CFData
check((object as AnyObject) === source, "a CFData is the object it was made from")
check(((source as CFMutableData) as AnyObject) === source, "so is a CFMutableData")
let provider = CGDataProvider(data: object)!
source.append(Data([5]))
check(CFDataGetLength(object) == 5, "the length follows the object")
check((provider.data! as AnyObject) === source && (provider.data! as Data) == Data([1, 2, 3, 4, 5]), "a provider reads its object")
source.length = 2
check((provider.data! as Data) == Data([1, 2]), "a shortened object is read as it is")

let value = Data([7, 8, 9])
let bridged = value as CFData
check((bridged as Data) == value, "Data goes through CFData and back")
check(bridged == (value as NSData) as CFData && bridged.hashValue == (Data([7, 8, 9]) as CFData).hashValue, "equal bytes are equal")
check(bridged != object, "other bytes are not")
check(String(reflecting: CFData.self) == "__C.CFDataRef", "the imported name")

let profile = CGColorSpace(name: CGColorSpace.sRGB)!.copyICCData()!
check(CFDataGetTypeID() == CFGetTypeID(profile) && (profile as Data).count == CFDataGetLength(profile), "CoreGraphics makes an object")
check(CGColorSpace(iccData: profile) == CGColorSpace(iccData: profile as Data), "a CFData passed as Any is read")

print("checks: \(checks)")
